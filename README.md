<div align="center">
<img width="1200" height="475" alt="GHBanner" src="https://ai.google.dev/static/site-assets/images/share-ais-513315318.png" />
</div>

# Instagram Android App (Jetpack Compose)

Ready-to-build Android project with automated CI/CD builds on every push.

View your app in AI Studio: https://ai.studio/apps/bf678899-6817-4f65-89c8-4ec64f7ad5f7

## Automatic Builds on Push

Every push to `main` or `master` automatically builds `app-debug.apk`:

- **GitHub Actions** (`.github/workflows/android.yml`):
  - Uses JDK 17, Android SDK (`android-36.1`), and Gradle Wrapper `9.3.1` with caching.
  - Restores `debug.keystore` automatically from `debug.keystore.base64` (or generates one via `keytool`).
  - Uploads the built APK as the `app-debug` workflow artifact.
  - Optional manual **release** build via *Actions -> Build Android App -> Run workflow* (requires GitHub Secrets: `RELEASE_KEYSTORE_BASE64`, `STORE_PASSWORD`, `KEY_PASSWORD`).
- **Codemagic** (`codemagic.yaml`):
  - Uses JDK 17, cached Gradle Wrapper, and `build.sh assembleDebug` to build and email the APK artifact.

## Build Locally (CLI)

**Prerequisites:** JDK 17 + Android SDK (`platforms;android-36.1`)

```bash
chmod +x build.sh
./build.sh assembleDebug
```

The APK will be generated at `app/build/outputs/apk/debug/app-debug.apk`.

## Run in Android Studio

1. Open Android Studio.
2. Select **Open** and choose this project directory.
3. Let Gradle sync (`.env.example` is used automatically if `.env` is not present).
4. Run `app` on an emulator or physical device (run `./build.sh` once if `debug.keystore` is missing).
