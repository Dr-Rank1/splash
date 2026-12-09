# Live services setup (Firebase + Play Games)

Splash! runs fully **without** any of this configured. Live backends start as no-ops; `LiveServices.bootstrap()` upgrades them only when Firebase initializes successfully.

Package id: `com.drrank1.splash`

---

## 1. Create the Firebase project

1. Open [Firebase Console](https://console.firebase.google.com/) → **Add project** (or pick an existing one).
2. Disable Google Analytics only if you do not want Analytics/Crashlytics linked (recommended: leave enabled).
3. Open the project → **Add app** → **Android**.
4. Android package name: `com.drrank1.splash`
5. App nickname: `Splash`
6. Register the app.

### SHA certificates (required for Google Sign-In)

From the machine that signs debug/release builds:

```bash
# Debug (typical)
keytool -list -v -alias androiddebugkey -keystore %USERPROFILE%\.android\debug.keystore -storepass android -keypass android

# Release (your upload keystore)
keytool -list -v -keystore path\to\upload-keystore.jks -alias yourAlias
```

Copy **SHA-1** and **SHA-256** into Firebase → Project settings → Your Android app → Add fingerprint.

---

## 2. Download `google-services.json`

1. Firebase → Project settings → Your apps → Android `com.drrank1.splash`
2. Download **google-services.json**
3. Place it at:

```
android/app/google-services.json
```

The Gradle file applies `com.google.gms.google-services` **only if this file exists**, so CI/local builds without Firebase stay green.

Do **not** commit this file (it is gitignored).

---

## 3. Enable Firebase products

In the Firebase console for this project:

| Product | Action |
| --- | --- |
| **Authentication** | Enable **Anonymous** and **Google** providers |
| **Cloud Firestore** | Create database (production mode), then paste the rules below |
| **Crashlytics** | Enable; ship one crash once to verify |
| **Remote Config** | Enable; add the keys listed under defaults below |
| **Analytics** | Enabled with the project (consent-gated in app) |

### Firestore security rules

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{uid} {
      allow read, write: if request.auth != null && request.auth.uid == uid;
    }
  }
}
```

Document shape written by the app:

```
users/{uid}: {
  updatedAtMs: number,
  progressJson: string   // full PlayerProgress v3 JSON
}
```

### Remote Config keys (optional overrides)

| Key | Type | Default meaning |
| --- | --- | --- |
| `ad_interstitial_daily_cap` | Number | 8 |
| `ad_interstitial_cooldown_sec` | Number | 120 |
| `ad_free_coins_daily_cap` | Number | 5 |
| `ad_free_coins_cooldown_sec` | Number | 180 |
| `hint_coin_cost` | Number | 15 |
| `rewarded_ad_coins` | Number | 25 |
| `event_banner_json` | String | `{"title":"...","artKey":"...","target":"...","enabled":true}` |
| `mission_pools_json` | String | empty = compiled pools |
| `force_update_min_version` | String | `0.0.0` |
| `ff_event_banner` | Boolean | false |
| `ff_cloud_save` | Boolean | true |

---

## 4. Google Play Games Services

1. Play Console → your game → **Play Games Services** → set up a Game project (link the same Firebase/Google Cloud project when prompted).
2. Create leaderboards (note each ID):

| In-game | Placeholder in `lib/live/pgs_ids.dart` |
| --- | --- |
| Endless best | `PGS_LB_ENDLESS` |
| Blitz best | `PGS_LB_BLITZ` |
| Boss Rush | `PGS_LB_BOSS_RUSH` |
| Weekly Gauntlet | `PGS_LB_WEEKLY_GAUNTLET` |
| Daily score | `PGS_LB_DAILY` |

3. Create achievements matching `AchievementId` → replace `PGS_ACH_*` placeholders in `pgs_ids.dart`.
4. Publish the Play Games configuration (at least to testers).
5. Ensure the signing certificate SHA-1 is registered in Play Games / linked OAuth client.

---

## 5. Verify offline / unconfigured

1. Delete or rename `android/app/google-services.json` if present.
2. `flutter run` — game must launch; Settings → Data & Privacy shows the backup card; Sign in toast says backup isn’t set up.
3. With `google-services.json` present and Auth/Firestore enabled: Sign in → win a stage → pause the app → confirm `users/{uid}` appears in Firestore.
4. Reinstall → Sign in with the same Google account → progress restores (or Choose progress if heavily divergent).

---

## 6. App code map

| Concern | Entry |
| --- | --- |
| Bootstrap / no-ops | `lib/live/live_services.dart` |
| Conflict policy | `lib/live/conflict_resolver.dart` |
| Debounced sync | `lib/live/progress_sync.dart` |
| Telemetry | `lib/live/telemetry.dart` |
| Remote Config | `lib/live/remote_config_service.dart` + `EconomyConfig` getters |
| PGS IDs | `lib/live/pgs_ids.dart` |
