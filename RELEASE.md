# Android release (APK + AAB)

This project builds its Android artifacts on GitHub Actions. No Android SDK is
needed on the development machine, and the signing key stays out of git.

## Before anything: back up the signing key

The local files are already ignored by git:

- `android/app/upload-keystore.jks` — the private signing key.
- `android/key.properties` — the passwords and alias.

Copy both files to a password manager or an encrypted drive. **If you lose the
keystore, you cannot publish an update with the same signature** and users will
have to uninstall the old app first.

## One-time GitHub setup

1. Install GitHub CLI: <https://cli.github.com/>
2. Log in:

   ```bash
   gh auth login
   ```

3. Upload the signing key and passwords as repository secrets:

   ```bash
   ./scripts/set_android_secrets.sh
   ```

   The script reads `android/key.properties`, encodes the keystore, and creates:

   - `ANDROID_KEYSTORE_BASE64`
   - `ANDROID_KEYSTORE_PASSWORD`
   - `ANDROID_KEY_PASSWORD`
   - `ANDROID_KEY_ALIAS`

4. Commit and push the workflow (and the app changes you want in the build):

   ```bash
   git add .github/workflows/android-release.yml scripts/set_android_secrets.sh
   git commit -m "ci: build signed Android releases"
   git push
   ```

## Build a release

### Manual build (artifacts only)

GitHub → **Actions** → **Android release** → **Run workflow**.

When it finishes, download `sega25-android` from the run's **Artifacts**
section. It contains:

- `Sega25-<version>.apk` — for direct install / sharing.
- `Sega25-<version>.aab` — for Samsung Galaxy Store, Huawei AppGallery, etc.

### Tagged build (GitHub Release)

```bash
git tag v1.2.0
git push origin v1.2.0
```

The workflow attaches the APK and AAB to the GitHub Release. The latest release
is available at:

`https://github.com/mohamedRajab0/Sega25/releases/latest`

## Store notes

- **Samsung Galaxy Store:** upload the `.aab` (or `.apk`), plus icon,
  screenshots, description, and the privacy policy.
- **Huawei AppGallery:** upload the `.aab`. Test Firebase sign-in on a Huawei
  device without Google Play services first.
- **Direct download:** use the GitHub Release `.apk` link. Do not host the APK
  on Firebase Hosting; its free daily transfer limit is too small for app
  downloads.
- Bump `version:` in `pubspec.yaml` before every store upload. Android needs a
  higher `versionCode` (the number after `+`).

## Troubleshooting

- If the build cannot find Android SDK 36 or NDK 28, check the
  **Install Android SDK packages** step in the workflow.
- If Gradle reports a signing error, re-run
  `./scripts/set_android_secrets.sh` and confirm all four secrets exist under
  **Settings → Secrets and variables → Actions**.
- Never commit `android/key.properties` or `android/app/upload-keystore.jks`.
