# SokoChai
Offline-first tea buying-center operations app: leaf weighing, factory dispatch reconciliation, grower advances and bonus estimates.

## Run
`flutter pub get && flutter run`

## Vercel
Build with Flutter stable: `flutter build web --wasm --release`. Set Vercel output directory to `build/web`; the included `vercel.json` enables SPA fallback.

## Android
`flutter build apk --release`. APK output: `build/app/outputs/flutter-apk/app-release.apk`. Publish the APK as `sokochai.apk` in a GitHub release for the in-app download link.

## Offline
Records and settings persist locally using SharedPreferences. Back up device data regularly; multi-device synchronization requires a separately deployed authenticated sync service.


## CI artifacts
GitHub Actions verifies Dart formatting, analyzer and engine tests, then builds the Flutter WebAssembly site and Android release APK. The workflow uploads both build artifacts. A release tag also publishes the APK.
