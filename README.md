<a href='https://play.google.com/store/apps/details?id=com.shenmareparas.chess'><img alt='Chess App Icon' src="https://github.com/shenmareparas/Chess/assets/112749923/54c38dbd-7a06-416e-8419-09f27654cbcd" width="140"/></a>

# Chess Offline: Play 2 Player

An offline chess application built with **Flutter**, **chessground** (by Lichess), and **Stockfish 19** (`multistockfish`). Supports single-player matches against Stockfish, local two-player games, customizable boards and piece sets, time controls, and automatic game save/resume.

<a href='https://play.google.com/store/apps/details?id=com.shenmareparas.chess'><img alt='Get it on Google Play' src='https://play.google.com/intl/en_us/badges/images/generic/en_badge_web_generic.png' width='240px'/></a>

## Screenshots

<p align="center">
  <img src="screenshots/slide1.png" width="19%" alt="Slide 1"/>
  <img src="screenshots/slide2.png" width="19%" alt="Slide 2"/>
  <img src="screenshots/slide3.png" width="19%" alt="Slide 3"/>
  <img src="screenshots/slide4.png" width="19%" alt="Slide 4"/>
  <img src="screenshots/slide5.png" width="19%" alt="Slide 5"/>
</p>

**Android development build** · `1.1.0+20` · [Release 2 setup and device checks](RELEASE_2.md)

## Features

- **Game Modes**:
  - **Single Player (vs. Stockfish 19)**: 6 difficulty presets (`400–2000 ELO`) plus Custom ELO (`400–3000`). Levels 1–2 include a randomized blunder pass (60% / 25% random legal moves) with `Skill Level 0`; Levels 3–6 and Custom ELO use `UCI_LimitStrength` and `UCI_Elo` with scaled think times (`300ms–2000ms`). The AI prefers moves that avoid threefold repetition when alternatives exist.
  - **Two Player**: Offline pass-and-play with 4 orientation modes (`Fixed`, `Auto-Rotate Board`, `Flip Pieces Each Turn`, `Flip Opponent Pieces`).
- **Time Controls**: Presets (`None`, `5m`, `10m`, `15m`, `20m`) or custom (`1–180m`), with optional Fischer Increment or USCF Simple Delay (`None`, `3s`, `5s`, `7s`, `10s`, or custom `1–30s`).
- **Gameplay**: Drag-and-drop, tap-to-move, premoves, interactive move history review, PGN/FEN export, undo/redo, captured pieces display, interactive Piece Guide, and automatic save/resume.
- **Customization**: 9 free board/UI themes, 6 piece styles with `Black & White` or `Match App Theme` piece colors (featuring theme-tuned luxury palettes and crisp silhouette outlines), toggleable coordinates/hints/history, sound effects, and haptic feedback.
- **Responsive Layout**: Edge-to-edge board on phones and adaptive fullscreen/dual-pane layouts on foldables and tablets.

## Hints, rewards and Chess Offline Pro

Offline matches and board review work without a purchase. Each new game starts with one free undo. An optional ad adds one undo credit. Tap Undo again to use it.

- **AI hints** — In a single-player game, tap **Hint** between Chess Guide and Settings on your turn. Watch a rewarded ad or use Pro to reveal a move calculated on the device. An arrow shows the suggested move. Tap the bulb to hide or show the arrow. Long-press the lit bulb for the move coordinates. You can view the same suggestion again until the position changes.
- **Match results** — Play again, return to the menu or review the board. Review is always ad-free. Eligible transitions can show an interstitial.

**Chess Offline Pro**

Unlock ad-free chess, unlimited undos and unlimited AI hints with a single lifetime purchase.

All nine themes and six piece styles are free. Existing Unlimited Undos Pack owners receive these benefits automatically. Use Restore Purchases in Settings after reinstalling.

## Privacy and controls

Since Android build 19, **Settings → General** links to the [Privacy Policy](https://shenmareparas.github.io/Chess/privacy-policy.html) and [Terms of Use](https://shenmareparas.github.io/Chess/terms-of-use.html) for both free and Pro players.

**Usage Analytics** starts off. Players can opt in to share usage, device, ad and purchase events with Firebase and turn collection off again at any time. Remote Config runs independently. Where available, **Ad Privacy Settings** controls advertising consent separately.

## Tech Stack

| Layer | Technology |
| --- | --- |
| Framework | Flutter and Dart |
| Architecture | MVVM with `provider`, `AppModel`, `SettingsViewModel` and `MatchHistoryViewModel` |
| Board Rendering | `chessground` (Lichess) |
| AI Engine | `multistockfish` (Stockfish 19 + embedded NNUE) |
| Rules / PGN / FEN | `dartchess` & custom bitboard/move engine |
| Persistence | `shared_preferences` |
| Audio | `sound_effect` |
| Ads and purchases | `google_mobile_ads`, `in_app_purchase` |
| Optional experiments and measurement | Firebase Remote Config and Analytics |

## Getting Started

### Prerequisites

- Flutter 3.47.0 or later with Dart 3.14.x or a compatible newer Dart 3 release, as required by [the locked dependencies](pubspec.lock)
- Xcode (for iOS) or Android SDK (for Android)

### Setup & Run

```bash
git clone https://github.com/shenmareparas/Chess.git
cd Chess
flutter pub get --enforce-lockfile
flutter run
```

### Release configuration

Debug and profile builds use Google sample ads. To test the standard rewarded undo flow, run `flutter run --dart-define=UNDO_STANDARD_PERCENT=100` on a clean debug install. Use `0` for the rewarded interstitial.

The current Android source uses five AdMob units. The older Pro Collection unit remains in AdMob but is unused by this source. The two undo formats share a 50/50 experiment. Best Move Hint has its own rewarded unit. Exit and Game Completed have separate interstitials with a shared cooldown.

1. Copy the [Release 1 JSON template](RELEASE_1.md) to a local file outside the repository.
2. Add the [two Release 2 placement IDs](RELEASE_2.md#android-admob-configuration) and supply the Android Firebase client settings if enabled.
3. Build with the combined file, replacing the example path with your own.

```bash
# Choose APK for direct installation or AAB for Google Play.
flutter build apk --release --dart-define-from-file="/path/to/chess-release-2-local.json"
flutter build appbundle --release --dart-define-from-file="/path/to/chess-release-2-local.json"
```

The Play bundle is written to `build/app/outputs/bundle/release/app-release.aab`. The APK is written to `build/app/outputs/flutter-apk/app-release.apk`. Android signing requires local keystore settings. Without the placement defines, release builds keep the original undo and exit units, reuse Exit for completed games and limit hints to Pro owners.

Set both `ENABLE_FIREBASE` and `ENABLE_ANALYTICS` to `true` to expose the optional switch. Collection still requires player opt-in. iOS uses sample IDs. The [release checklist](RELEASE_2.md#device-checks-before-publishing) covers store purchases, ad behavior and device testing.

### Analysis & Tests

```bash
flutter analyze
flutter test
flutter test --dart-define=ENABLE_FIREBASE=true --dart-define=ENABLE_ANALYTICS=true test/monetization_test.dart
flutter test -r expanded test/benchmarks/match_history.dart
```

The [codebase audit](CODEBASE_AUDIT.md) includes regression results and host benchmark timings. The [CI workflow](.github/workflows/checks.yml) checks Flutter and the screenshot editor. Run `bun run typecheck` and `bun run build` inside `screenshots_editor/` after installing its locked dependencies.

## Match history and recovery

Reviewing a move uses a separate board. Background saves preserve the entire live game, including promotions, remaining time and delay. Undoing to the starting position clears the saved match. The first valid read of a legacy save migrates it into a versioned snapshot without deleting menu clock preferences.

The chess clock uses elapsed time to account for delayed callbacks. Stockfish searches run in order so overlapping hint and AI requests cannot write commands simultaneously.

## Project Structure

```text
lib/
├── main.dart                 # App entry point & initialization
├── model/                    # AppModel, GameState, MatchSnapshot, themes, preferences
├── view_models/              # Settings commands and match history playback
├── logic/                    # ChessBoard, GameController, StockfishService, timers, audio, storage
└── views/                    # MainMenuView, ChessView, SettingsView, PieceGuideView, components
```

## License

This project is licensed under the terms of the [LICENSE](LICENSE) file.
