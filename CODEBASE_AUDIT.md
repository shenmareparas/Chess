# Chess codebase audit

## Implementation update

The original findings below describe the working tree **before** the changes. Use this section for current status. File and line references in the original audit are historical.

### Implemented

| Area | Result |
|---|---|
| Persistence | Fixed all three reproduced defects and an additional restore defect that reset 37 seconds remaining to five minutes. Live and review boards are separate. A versioned MatchSnapshot preserves moves, promotions, clock durations, remaining delays and match settings. Saves, clears and reads run in order. Build 18 records migrate on a valid read while retaining global timer preferences. Invalid positions are rejected before replacing the active session. |
| Clocks and engine | TimerService uses monotonic elapsed time, accounts for delay overshoot, clamps expiry to zero and preserves display throttling. EngineSearchQueue reserves each slot before waiting and releases it on failure. Stockfish invalidates pending requests on cancellation. The notation cache compares structural move keys. |
| MVVM | Retained Provider and the AppModel facade. Extracted SettingsViewModel and MatchHistoryViewModel. The controller depends on MatchHost, rendering takes BoardPresentation, and storage accepts a snapshot. The exit dialog has its own file. Hint ad calls go through the view model. Notification services can be replaced in tests. AppModel decreased from 1,442 to 1,228 lines. |
| Performance | An unchanged board signature skips redundant controller synchronization on widget updates. The visible history board replays only the difference between successive review positions. Saving uses one serialized preference entry after migration. |
| Naming and cleanup | Replaced MoveStackObject and pushMSO with MoveRecord and reapplyMoveRecord. Split shared_functions.dart into player, coordinate and piece asset helpers. Moved MainActivity into its declared Kotlin package without changing the application ID. Aligned SDK constraints with the lockfile and constrained both UI packages. |
| Editor | Removed three unreferenced UI wrappers and three direct Radix dependencies. Removed the unused cH binding. Added a typecheck script and updated the Bun lockfile. |
| Automation | Added .github/workflows/checks.yml for analysis, tests, analytics flags, editor type checking and production builds. Local checks are summarized below. The hosted workflow has not run here. |

### Measurements

Run `flutter test --no-pub -r expanded test/benchmarks/match_history.dart`. These are host Flutter test VM timings in **microseconds**, shown as median / p95. Each case used 1,500 warmups and 1,000 samples. The workload repeats a knight cycle with draw adjudication disabled. The review round trip starts at the initial position, replays to one ply before the end and returns to live play.

| Half-moves | Warm board data | Encode move list | Review round trip |
|---:|---:|---:|---:|
| 20 | 11 / 16 | 1 / 1 | 1 / 1 |
| 100 | 11 / 17 | 3 / 4 | 3 / 4 |
| 300 | 12 / 13 | 11 / 12 | 9 / 10 |

The benchmark excludes platform storage, engine searches, widget layout and rasterization. Small differences near timer resolution are noise. There is no pre-change timing baseline for claiming a speedup.

### Verification and remaining work

- Flutter analysis passed with zero issues. All 214 tests passed, including 15 new regression cases. Separate runs passed all five analytics-enabled tests and the 27 tests in the release and purchase subset. These repeat tests from the main suite. The history benchmark passed separately.
- The import scan reached all 86 production Dart files from main.dart and detected no remaining import cycles. There are 17 test files plus the standalone benchmark.
- The screenshot editor passed frozen installation, strict unused-code type checking and the Next production build. The build logged Webpack cache warnings involving node-fetch.
- Flutter 3.50.4 built the Android debug APK and iOS simulator app. The Android toolchain warns that in_app_review and sound_effect still apply the Kotlin Gradle plugin.
- Coverage remains unavailable. The isolated audio tests passed but yielded an empty LCOV file. A full retry with temporary package-import test copies crashed inside the Dart VM source report filter. The temporary copies were removed. No coverage percentage is inferred.
- Physical Android and iOS devices were unavailable. Release-mode frame timing, memory, real store transactions, native AI races, notifications and in-place upgrades from build 18 still need device verification. The migration test uses mock preferences.
- AppModel continues to own menu and match coordination, entitlement flows and service startup. Further extraction, broader lint adoption and editor export memory optimization remain follow-ups. No store submission or release deployment was performed.

---

## Original audit

**Review target** · Flutter 1.1.0+19, working tree based on `4975017`. Includes local edits and untracked release work. References use the file locations at review time. Paths starting with model, logic or views are under lib.

**Release recommendation** · Fix the three reproduced storage defects first. They can lose moves, revive undone moves or reset clock settings. Address clock accuracy and engine concurrency next. Keep Provider and migrate one feature at a time. There is no evidence supporting mass deletion of Flutter files.

## Scope and verification

| Area | Method and result |
|---|---|
| Flutter | Scanned 81 production Dart files, 18,738 lines and 15 test files. Traversed imports, exports and parts from main.dart, checked dependency references and reviewed gameplay, startup, persistence, UI, services and lifecycle paths. |
| Static analysis | `flutter analyze --no-pub` passed. Only two explicit lint rules in analysis_options.yaml, both about imports. Analyzer success does not prove public APIs are used. |
| Tests | `flutter test --no-pub -r expanded` passed 199 tests. The five monetization tests also passed with ENABLE_FIREBASE and ENABLE_ANALYTICS both true. |
| Additional evidence | Temporary Flutter tests used mock SharedPreferences and a two-player AppModel. Results below are stored values, not physical-device observations. Removed the probes after use. |
| Coverage | Flutter test shell segfaulted with coverage enabled while loading audio_service_test, in_app_purchase_service_test and top_bar_test. A serial retry also crashed on audio_service_test. Stopped stalled runs. No reliable coverage percentage. This does not establish an app crash. |
| Editor | Scanned 32 TS/TSX files and package references. Local tsc with --noEmit --incremental false --noUnusedLocals --noUnusedParameters reported TS6133 at slide-canvas.tsx:932. |
| Platforms | Spot-checked Android and iOS entry points, analytics defaults, Android build settings and asset declarations. No native builds, store transactions, real notification delivery, upgrade runs, release size measurement or device profiling. Generated output, vendor packages, local logs, marketing content and agent tooling excluded from product source findings. |

This is a repository-wide static audit with targeted runtime tests. It does not certify every method or prove that a suspected hot path causes missed frames. P1 means fix before release, P2 means schedule next, P3 means maintainability or measurement work.

## P1 · Reproduced persistence problems

### 1. Backgrounding during review can truncate the game

In a two-player game, play e4 and e5, save, select history index 0 and call the same immediate save used on inactive or paused. After 50 ms the stored list changed from `[52-36, 12-28]` to `[52-36]`. The live second move disappeared from storage.

- views/chess_view.dart:136–145 calls the immediate save. model/app_model.dart:825–840 physically pops moves into historyRedoStack for review. logic/game_state_storage.dart:30–47 serializes only the shortened board stack.
- Explicit save-and-exit returns to live play first at app_model.dart:579–588. Background and debounced saves lack that protection. A debounce scheduled before review can also fire during review.
- Capture an immutable live move list before awaiting storage. As an interim fix, append the reversed review stack to the displayed stack, excluding actual undone moves. Keep promotion information. Do not resume clocks or start the AI just to serialize.
- **Acceptance** · After backgrounding, debouncing or exiting at any review index, a fresh model restores the complete live FEN, moves, clocks and turn. Include review of the starting position, promotion, castling and a branch after undo.

### 2. Undoing to the start leaves an obsolete save

Continuing the probe, return to live play, undo twice and call saveAndExitChessView. The model had zero moves but storage still returned `[52-36]`.

- logic/game_controller.dart:285–291 removes opening metadata. model/app_model.dart:771–775 requests a save, but lines 1304–1320 skip empty histories. Save-and-exit also skips writing and leaves the old record intact.
- Define the empty-game contract. Given the current no-save-before-first-move behavior, clear the match record on genuine undo to zero. Cancel pending writes first and sequence the clear after older saves. A review cursor at the start must preserve the live game.
- **Acceptance** · Persist one move, undo it, then test background, exit and restart separately. Resume must be unavailable. Redo and save should restore exactly one move.

### 3. Clearing a game deletes timer preferences

Set delay mode with five seconds through UserPreferences, await clearGameState, then load a fresh UserPreferences. The probe returned `0 increment` instead of `5 delay`.

- model/user_preferences.dart:95–96,239–250 and logic/game_state_storage.dart:24–25,70–71,135–136 share timerIncrement and timerMode. New game, discard and end-game paths call clear at app_model.dart:511,573,995. Editing defaults can also overwrite a saved match's timer settings.
- Give settings and match snapshots separate keys. Read legacy values before clearing anything. Preserve the existing defaults when migrating. Avoid changing global preferences while restoring a match (app_model.dart:1375–1378).
- **Acceptance** · Save a delay game, change menu defaults to increment, resume the original delay game and finish it. After relaunch the menu must retain increment. Repeat from a legacy installation.

## P2 · Correctness risks found by inspection

| Risk and evidence | Recommended change and test |
|---|---|
| Partial save or malformed data. logic/game_state_storage.dart:37–76 reads mutable state after an await, issues 17 preference operations including a presence flag and ignores false results. The loader's catch ends before parseMoves:147 and app_model.dart:1333–1380 casts values and indexes enums. | Store a single versioned snapshot with validated fields. Decode into a temporary session before replacing active state. Reject bad square ranges, malformed moves, missing fields and unknown enum values. Test interrupted writes, migration and failed writes. |
| Save ordering. app_model.dart:579–594 awaits persistence and refresh before freezing AI and clock. The immediate method returns void while its write continues. Inactive and paused can both flush. | Freeze input and cancel engine work first. Serialize saves and clears per session, reject stale revisions and return a Future for explicit exits. Test a delayed write completing after discard, new game and AI reply. |
| Clock drift. logic/timer_service.dart:98–126,157–170 subtracts 100 ms per callback. A late callback can cover more than 100 ms. | Use monotonic elapsed time and a baseline per turn. Deduct delay before charging main time, carry overshoot, settle before switching turns and reset baseline on resume. Inject elapsed time and simulate 350 ms stalls, rapid switches and expiry once. Preserve display throttling. |
| Search overlap. logic/stockfish_service.dart:145–176 lets B and C await A's same future. Both can proceed when A finishes and overwrite shared completers. Either finally block can clear the other's active marker. | Reserve the queue slot synchronously before awaiting. Give each search a request ID and settle cancelled requests. With a fake engine submit AI, hint and replacement AI before A finishes. Assert one active command stream and no stale move. Preserve the session and position guards in app_model.dart:437–451. |
| Position cache equality. logic/chess_notation_service.dart:28–46 treats an Object.hash result as identity. A collision could reuse the wrong position. | Compare a structural record of source, destination and promotion. Test diverging same-length histories and underpromotions against a fresh replay. |

## MVVM assessment

Provider is already a workable composition mechanism. GameState, TimerService, UserPreferences and ChessBoard provide useful separation. ChessView uses selectors, unsubscribes listeners and handles dialogs outside build. The main weakness is ownership of mutable game state across the view model, controller and UI.

| Boundary | Evidence | Target |
|---|---|---|
| App scope | model/app_model.dart has 1,442 lines, 35 direct notifyListeners statements, public setters forwarding into GameState at 115 onward, plus 368 lines of debug extensions. It coordinates preferences, navigation, undo accounting, hints, reminders, assets, ads and saves. | Retain a thin AppModel facade while extracting MatchViewModel, SettingsViewModel and menu state. Expose read-only projections and commands. Keep local animation and dialog state in widgets. |
| Gameplay | AppModel imports GameController, which retains the whole AppModel at logic/game_controller.dart:21. Move completion around 336–451 updates game rules, timers, feedback and AI. | Have a match session own board, live history, turn and result. Return a typed move outcome. Let the view model trigger sound, haptics and engine work once per committed move. |
| Persistence | GameStateStorage accepts AppModel and returns Map<String, dynamic>. | Inject a repository that accepts a MatchSnapshot. The repository owns schema, migration, validation and ordering. No Provider or widget imports needed. |
| Board | logic/chessground_adapter.dart:146,219 accepts AppModel. chess_board_widget.dart:175–202 listens to global changes and consumes a one-shot animation flag. | Pass a board projection containing position revision, orientation, last move, interaction state and visual settings. Keep chessground-specific translation near the widget. |
| UI effects | views/components/chess_view/hint_button.dart:34 accesses AdService directly. AppModel handles the exit ad and rating flow at 664–700. | Centralize eligibility and reward accounting behind commands, keeping SDK presentation and modal context at the UI boundary. Verify cancellation and duplicate callbacks. |
| Imports | One cycle group contains AppModel, GameController, GameStateStorage and ChessgroundAdapter. Another contains ChessView, game_info_and_controls.dart and restart_exit_buttons.dart. | Break the first via the snapshot and board inputs above. Move showExitDialog from chess_view.dart:766 into a leaf dialog file or pass a callback. Recheck dependency cycles. |

**Migration order** · Add characterization tests, extract snapshot and storage, split history from live play, then isolate clock and engine interfaces. Move settings and effects last. Keep current screens working through forwarding methods until each caller has moved. Avoid introducing a second state-management library.

## Performance audit

The following are measurement priorities, not measured slowdowns. Begin with profile builds on a lower-end Android phone and an iPhone. Record the same moves, settings and engine difficulty across runs. Separate cold startup from warm runs.

| Priority | Path and cost | Experiment and decision |
|---|---|---|
| P2 | Board synchronization. chess_board_widget.dart:157–165 synchronizes on widget update even though the model listener at 175–199 already checks signatures. The adapter builds FEN and interactive legal moves before comparing old and new data. | Count syncs, legal move generations and controller updates per move, theme change and rotation. Skip unchanged position work before building GameData. Include interaction changes such as promotion, history and AI turn in the key. |
| P2 | History. chess_notation_service.dart:28–88 caches positions but scans the prefix each time. Repeated lookups over a growing game can sum to quadratic comparisons. app_model.dart:792–839 also walks the move stack synchronously on jumps. | Trace 20, 100 and 300 plies, undo/redo, branch and fast scrubbing. If significant, maintain an immutable position per ply and invalidate the changed suffix. Check memory growth alongside speed. |
| P2 | Storage. Each save maps all moves to strings and updates multiple keys. The 400 ms debounce helps bursts but cannot eliminate lifecycle duplicates. | Record bytes, duration and revision per write. Coalesce unchanged lifecycle snapshots while preserving clock changes. Never omit the final valid save for speed. |
| P3 | Startup. main.dart:15–34 awaits orientation, UI mode, settings and monetization before runApp. Logo completion then gates assets, services and Firebase. app_model.dart:739–753 preloads pieces and audio. | Measure launch to first frame, menu ready and first playable board separately. Trace logo failure and slow I/O. Defer only nonessential work, preserving analytics opt-in and entitlement checks. |
| P3 | Rendering and memory. The board has a manual listener plus selectors around it. PieceImageCache already deduplicates in-flight work and evicts images. Its callers own cloned image handles. | Rotate, change styles, open settings and restart 20 times. Compare retained images and heap after GC. Check handle disposal before increasing cache size. Measure rebuilds before splitting widgets. |
| P3 | Editor export. screenshots_editor/src/components/editor/screenshot-editor.tsx:517–520,663 builds PNG data URLs and ZIP entries. Base64 increases payload size and simultaneous buffers can raise peak memory. | Export the largest project and measure peak browser heap and wall time. If needed use blobs, release each canvas promptly and bound concurrency. Verify exported dimensions and file names. |

**Proposed performance gates** · Collect p50/p95/p99 UI and raster durations, missed frames, peak memory, engine response latency and cold-start time. At 60 Hz each rendering stage has roughly 16.7 ms per frame, at 120 Hz roughly 8.3 ms. Compare like-for-like device traces over at least five runs. Reject regressions in move legality, clock accuracy or saved history even when rendering improves. Keep the existing throttled timer notifier, selector isolation, notation prefix cache and image LRU unless measurements justify replacing them.

## Dead code, files and dependencies

| Confidence | Finding | Action |
|---|---|---|
| High for reachability | All 81 Dart production files are reachable from main.dart through import, export or part directives. No disconnected production Dart file identified. A lexical pass over common class and method declarations found no clear one-reference deletion candidate. | Delete no Dart files on this evidence. Reachability includes debug paths, barrel exports and declarations inside used files. Check public members with IDE reference search and release size analysis before removal. |
| High | The editor's slide-canvas.tsx:932 destructures an unused cH. Other cH occurrences are in use. | Remove only that binding, retain the prop type if callers need it, then rerun strict TypeScript checks. |
| Medium-high | No incoming source imports found for screenshots_editor/src/components/ui/card.tsx, dropdown-menu.tsx or tooltip.tsx. No source use found for @radix-ui/react-popover. The dropdown and tooltip packages appear only in their respective wrappers. | Confirm these are not intentionally retained scaffolding. Remove unused wrappers and corresponding direct dependencies together, update bun.lock, build and smoke-test editing, upload and export. |
| Keep | cupertino_icons has no direct Dart package import but provides icon assets used by CupertinoIcons. react-dom supports Next and tailwindcss-animate is loaded by tailwind.config.ts. | Exclude these from automated unused-import cleanup. |
| Keep | Debug dashboard, app_model_debug.dart, iOS AppDelegate Stockfish link hook, legacy pieceTheme preference fallback and launcher icon inputs have conditional, migration or build-time roles. | Exercise debug and release paths before pruning. The 37 tracked image files under assets/images match the logo plus six piece sets by count. No per-asset runtime usage claim. |

No source, dependency, lockfile or asset was removed. Local build caches, ignored files and release notes are outside the deletion list.

## Naming and organization

| Current | Suggested | Reason |
|---|---|---|
| model/app_model.dart | view_models/app_view_model.dart after feature extraction | Name the role after responsibilities narrow. Avoid a repository-wide rename during storage fixes. |
| MoveStackObject, mso, pushMSO | MoveRecord, record, reapplyMoveRecord | Describes a reversible move and its purpose. Keep MoveMeta distinct as outcome metadata. |
| logic/shared_functions.dart | square_coordinates.dart, player.dart and presentation formatting helpers | Move tile arithmetic, oppositePlayer and display formatting to their owners. |
| Player.player1 / player2 vs playerSide and selectedSideP1 | Distinguish player seat, piece color and orientation in names and types | Document the mapping first. Stored enum indexes make reordering unsafe without migration. |
| timerAccuracyMs and raw 'increment' checks | tickInterval and TimerMode enum with explicit storage codec | Tick frequency does not guarantee accuracy. game_controller.dart:380 bypasses TimerModes constants. Preserve existing stored strings. |
| getDifficultyElo, customAiElo and ELO labels | Use Elo in prose and consistent Elo suffixes in Dart | Separate difficulty level from rating. Keep external analytics and preference keys stable. |
| views/components/chess_view/game_info_and_controls/moves_undo_redo_row/ | views/match/history/ | Group move list and undo controls by feature. Avoid paths that mirror each layout widget. |
| android/app/src/main/kotlin/com/pscottzero/en_passant/MainActivity.kt | kotlin/com/shenmareparas/chess/MainActivity.kt under the same source root | Match the declared package and Gradle namespace. Move the file only. Preserve applicationId, signing and store identity. |

Other maintainability work includes reconciling pubspec's Dart >=3.0.0 declaration with the lockfile's >=3.14.0 and Flutter >=3.47.0, and replacing the two UI dependencies declared as any with tested ranges. Verify the intended minimum SDK in CI before changing constraints. Introduce discarded_futures and unawaited_futures gradually, documenting intentional background effects.

## Verification and delivery plan

1. **Storage fixes, medium effort** · Commit failing regression tests for the three probes first. Add malformed record, interrupted write and legacy migration fixtures. Separate preferences from match data and protect history before broad refactoring.
2. **Time and engine, medium effort** · Introduce deterministic elapsed time and a controllable fake transport. Test timeout, cancellation, stale replies and disposal. Exercise actual Stockfish initialization on both platforms.
3. **MVVM extraction, larger effort** · Move session ownership behind commands, then split settings and menu state. Gate each step on the current default suite, both analytics flags, orientation, narrow screens, promotions, draw handling and undo/redo.
4. **Tooling and cleanup, small independent changes** · Isolate notification plugins in unit tests. Existing logs include MissingPluginException and LateInitializationError even in passing tests. Reproduce coverage crashes with the individual files and record Flutter version and native crash logs. Add automated analysis and test checks. No GitHub Actions workflow was present in this checkout.
5. **Profile and release verification** · Run the device matrix above. Test opt-in, opt-out, restart and upgrade from build 18 with real platform storage. Android and iOS declare analytics collection off by default. Verify that remote config, ad consent and Pro ownership remain independent of analytics. Check purchase restoration, reward cancellation and notification permission denial separately.

### Repeatable checks

Run from the repository root with the locked dependencies installed.

```sh
flutter analyze --no-pub
flutter test --no-pub -r expanded
flutter test --no-pub --dart-define=ENABLE_FIREBASE=true --dart-define=ENABLE_ANALYTICS=true test/monetization_test.dart
(cd screenshots_editor && node_modules/.bin/tsc --noEmit --incremental false --noUnusedLocals --noUnusedParameters)
```

The first three commands passed on the reviewed tree. The last command reports the unused binding. The additional storage probes used the setup from test/app_model_test.dart with mock preferences and the sound channel stub. Their reproduction steps and expected outcomes are in the P1 section.
