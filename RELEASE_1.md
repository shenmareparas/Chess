# Release 1 monetization

## Android setup

The default build uses the existing production Android units only in release mode. Debug and profile builds use Google sample units. iOS still uses sample units. No Firebase project is selected by default.

The local Android configuration is in `~/Documents/Skydive/chess-release-local.json`, outside version control. It selects Firebase project `chess-2db87` for `com.shenmareparas.chess`, enables Remote Config, leaves Analytics disabled, and assigns 50% of installations to Undo Reward Ad V2 (`ca-app-pub-1620835257397609/5186316714`). The other installations retain the original rewarded interstitial. Both grant one undo.

Build locally without publishing:

```sh
flutter pub get --enforce-lockfile
flutter build apk --release --dart-define-from-file="$HOME/Documents/Skydive/chess-release-local.json"
```

For another machine, recreate the local file using the template below. Use client configuration only. Never include a service account or store signing key.

```json
{
  "UNDO_REWARDED_ANDROID": "replace_with_full_ad_unit_id",
  "UNDO_STANDARD_PERCENT": 50,
  "ENABLE_FIREBASE": true,
  "ENABLE_ANALYTICS": false,
  "FIREBASE_APP_ID": "replace_with_android_firebase_app_id",
  "FIREBASE_PROJECT_ID": "replace_with_project_id",
  "FIREBASE_SENDER_ID": "replace_with_project_number",
  "FIREBASE_API_KEY": "replace_with_android_client_api_key"
}
```

```sh
flutter run --dart-define-from-file=/absolute/path/to/local.json
```

Use the same defines when building a release. Firebase uses explicit Dart options. Keep Analytics off until the app's disclosures and consent handling cover collection. Build 18 uses a build-wide flag. From build 19 the flag exposes an optional Usage Analytics switch and collection requires opt-in. UMP eligibility controls ad requests separately. Set ENABLE_ANALYTICS to true only for an appropriate build and verify events in Firebase DebugView before rollout.

## Experiment

For clean debug installs, run `flutter run --dart-define=UNDO_STANDARD_PERCENT=100` for rewarded ads or use 0 for rewarded interstitials. Remote values cached on an existing installation take precedence. A missing or invalid production rewarded ID keeps Android on the original unit. Each installation has a persistent bucket from 0 through 99.

| Remote Config number | Default | Behavior |
| --- | --- | --- |
| undo_standard_percent | Build value or 0 | Buckets below the percentage use standard rewarded |
| exit_min_moves | 6 | Half-moves, bounded to 2–200 |
| exit_min_seconds | 30 | Foreground seconds since starting or resuming a saved match, bounded to 10–3600 |
| exit_cooldown_seconds | 120 | Since either full-screen impression, bounded to 60–86400 |

Fetched values apply on the next launch. The first new match after installing this update is exempt from exit ads, including for existing users. A saved first match retains its exemption. Undo ads remain optional. One ad earns one credit, which the player uses by tapping Undo again.

## Verification before rollout

- Check both formats on Android using test ads. Cancel should grant nothing. Completion should grant exactly one credit. Offline or failed display should grant one fallback credit.
- Check purchase, pending payment, cancellation and restore using a store test account. Verify premium players see no ads. Product ID remains `remove_ads`.
- Test consent changes, first match, short matches, a qualifying exit, and an exit immediately after a rewarded impression.
- Check the events below with Analytics enabled. Register undo_variant and placement as event-scoped dimensions. Compare total revenue per eligible user and retention between groups. Keep reward quantity and prices unchanged during the experiment.

| Events | Use |
| --- | --- |
| game_started, game_completed, match_exit | Match volume and exit outcome |
| undo_used, premium_offer (placement undo), undo_ad_accepted | Undo demand and opt-in |
| undo_reward_completed, undo_fallback, undo_ad_skipped | Earned, unavailable and skipped credits |
| chess_ad_load_failed, chess_ad_show_failed, chess_ad_shown, chess_ad_paid | Placement performance and paid callback value in currency units |
| premium_offer, premium_checkout, premium_unlocked | Purchase funnel |

Use store reporting for purchase revenue. The custom unlock event records an entitlement transition. Avoid adding custom paid events to automatically reported AdMob revenue for the same impressions.
