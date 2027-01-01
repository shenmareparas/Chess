# Chess Offline Pro • Android 1.1.0 (20)

## Open testing submission

Google Play accepted the signed build 20 app bundle for review with a 100% Open testing rollout and release notes in all 19 locales. The last observed status was **Changes in review**. See [Publishing overview](https://play.google.com/console/u/0/developers/5625933656259473047/app/4975903409064618273/publishing) for the current status. Production was unchanged.

## Build 20 changes

- Preserve the live game while reviewing earlier moves and clear obsolete saves after undoing to the start.
- Restore the actual remaining time and delay. Keep menu clock preferences independent of saved games.
- Serialize engine searches and preserve all nine free themes and six free piece sets.

## Build behavior

Existing `remove_ads` owners get unlimited AI hints, unlimited undos and ad removal. All nine themes and six piece styles are free. The Pro Collection ad unit is parked for future use. The app ignores its previous build define.

The Hint button between Chess Guide and Settings is available on the human turn in AI games. Stockfish runs locally. The arrow can be hidden and shown again without changing the position. The same position can be viewed again without another ad. Skips and ad failures do not unlock new rewards. The original offline undo fallback is unchanged.

Play again and Main menu use the same first-match, minimum move, minimum duration, and full-screen cooldown checks. Review board never shows an ad. Elapsed time is for this session, excluding background time. The app does not include post-game engine analysis in this release.

## Android AdMob configuration

Use Android app `com.shenmareparas.chess` (AdMob app suffix 1433142370). The Release 2 local configuration extends the Release 1 JSON with two active production IDs under publisher `ca-app-pub-1620835257397609`. The reward column describes the app behavior.

| Local define | Unit and ID suffix | Format | Reward |
| --- | --- | --- | --- |
| HINT_REWARDED_ANDROID | Best Move Hint • 4105169337 | Rewarded | 1 hint |
| COMPLETED_INTERSTITIAL_ANDROID | Game Completed • 9165924326 | Interstitial | None |

A missing ID hides that rewarded action in release mode. The completed transition falls back to the existing exit unit. Debug builds use Google sample units. From build 19, ENABLE_ANALYTICS makes Usage Analytics available under Settings → General. Collection defaults off until the player opts in. Remote Config remains separate. Before publishing, verify events in Firebase DebugView and review disclosure and consent requirements separately from UMP ad eligibility.

```sh
flutter test --no-pub
flutter analyze --no-pub
flutter build apk --debug --dart-define=UNDO_STANDARD_PERCENT=100
flutter build apk --release --dart-define-from-file="$HOME/Documents/Skydive/chess-release-2-local.json"
```

## Store and mediation experiments

Keep the one-time product ID. Update its display name to Chess Offline Pro and describe all benefits. Check existing prices first. Suggested test points are ₹99 / ₹149 in India, Rp15,000 / Rp29,000 in Indonesia, ₱59 / ₱99 in the Philippines and $2.99 / $4.99 in the US. The store controls localized prices. Compare net proceeds per eligible user, conversion and refunds. No prices have been changed.

After the ad units have a baseline, evaluate one bidding partner at a time on one rewarded placement. Confirm publisher onboarding, supported markets, data disclosures, consent and adapter compatibility before enabling it. Hold pricing and ad frequency constant during that test. Compare revenue per eligible player, show rate, latency, crashes and retention. No mediation partner is enabled by this build.

## Device checks before publishing

- Use the debug APK for ad interaction tests. Check both player colors, castling, promotions, a canceled hint, a move during calculation, and timed games.
- Check that saved free themes and piece colors survive an upgrade. Verify an existing owner's restore with a licensed store tester.
- Confirm the first game and immediate post-reward transitions skip ads. Verify eligible results on replay and exit, including a missing interstitial.
- Validate the intended store version code and complete Android device testing before distribution. iOS production configuration is separate.
