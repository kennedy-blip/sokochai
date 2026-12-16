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

## Home Beacon

The app includes a native Home Beacon screen for house announcements, maintenance
notices and visitor feedback. It calls the public Supabase RPC endpoints directly
over HTTPS and builds its own Flutter UI.

The integration is configured in `lib/home_beacon/home_beacon_client.dart`.
The publishable key is intended for client-side use; never put a Supabase
`service_role` key in the app. The feedback form is shown only when the public
house configuration returns `feedback_enabled: true`. Announcements and settings
are refreshed when the Beacon tab opens and every five minutes while it is active.

To connect a different Home Beacon house, update the project ID, Supabase URL and
publishable key in the client, then rebuild the web app and APK.
