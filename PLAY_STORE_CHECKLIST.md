# Play Store Publish Checklist — Sega 25

**Package:** `com.mohamedrajab.sega25` (changed from `com.example.sega25` — you must create a NEW Firebase Android app for this package before release)
**Version:** `1.0.0+1` in `pubspec.yaml` (versionCode 1, versionName 1.0.0)

## 0) One-time Firebase
1. Firebase Console → sega25-new → Project Settings → Add app → Android → `com.mohamedrajab.sega25`
2. Download new `google-services.json` → replace `android/app/google-services.json`
3. Re-run `flutterfire configure` if needed (regenerates `lib/firebase_options.dart` with new android appId) — or keep current web/ios entries and add the new android entry manually.
4. Keep old `com.example.sega25` client in google-services.json until you migrate testers, then remove it.

## 1) App integrity
- [ ] `flutter pub get`
- [ ] `flutter analyze` → 0 errors
- [ ] `flutter test` (widget_test passes)
- [ ] Manual QA: local 2P, AI ×4 levels, online create/join, friends, leaderboard, EN/AR

## 2) Signing (upload key)
```bash
keytool -genkey -v -keystore android/app/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
# fill prompts (Mohamed Rajab, etc.)
cp android/key.properties.example android/key.properties
# edit key.properties with your passwords + storeFile=upload-keystore.jks
```
`key.properties` is gitignored. Never commit it. Enroll in **Play App Signing** (Console does it by default).

## 3) Build artifact
```bash
flutter build appbundle --release
# output: build/app/outputs/bundle/release/app-release.aab  → upload this to Play
# optional local install: flutter build apk --release && adb install build/app/outputs/flutter-apk/app-release.apk
```
Requirements met: `compileSdk 35`, `targetSdk 35`, `minSdk 23`, 16 KB readiness (NDK 27), no sensitive permissions.

## 4) Play Console setup
1. **Create app:** Play Console → Create app → App name `Sega 25` → Game or App → Free, no ads.
2. **Package name** will be `com.mohamedrajab.sega25` on first AAB upload — immutable after.
3. **Store listing:** copy from `play_store/store-listing.md`; upload 512×512 icon, 1024×500 feature graphic, ≥4 screenshots, categorize Board/Strategy.
4. **Policy:** host `PRIVACY_POLICY.md` and paste URL in Policy → Privacy Policy. Declare data safety per `play_store/DATA_SAFETY.md`. Declare encryption in transit, deletion = Yes.
5. **Content rating:** IARC questionnaire → likely Everyone.
6. **Data safety:** fill per sheet; no location/financial/health.
7. **App content:** Target audience 13+, no ads, no in-app purchases (check accordingly).

## 5) Tracks
- Internal testing → push 1.0.0+1, add testers, verify online works on release bundle.
- Closed → Open → Production. Use staged rollout.

## 6) After publish
- Tag release: `git tag v1.0.0 && git push origin v1.0.0`
- Bump pubspec `version: 1.0.1+2` for next release (increment versionCode each upload).

## Known blockers fixed
- Package `com.example.sega25` → `com.mohamedrajab.sega25` + Kotlin package move
- Signing from debug → `key.properties` release config, `targetSdk 35`, `compileSdk 35`
- Privacy policy + data safety docs added
- Label `sega25` → `Sega 25`, permissions minimal
