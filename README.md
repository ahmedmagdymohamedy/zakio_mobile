# Zakio

## Run

```sh
flutter run                               # the app
flutter run -t lib/mascot_lab_main.dart   # the mascot preview (developers only)
```

## Build

```sh
flutter build apk --release         # Android APK
flutter build appbundle --release   # Android App Bundle (Google Play)
flutter build ipa --release         # iOS (App Store)
```

## Deploy to the stores

```sh
./scripts/deploy_stores.sh --check   # preflight only — builds and uploads nothing
./scripts/deploy_stores.sh           # Google Play internal testing + TestFlight
```

Raise `version:` in `pubspec.yaml` first — a store never accepts the same build number twice.
Details: `scripts/README_release.md`.
