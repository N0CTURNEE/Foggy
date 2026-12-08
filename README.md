# Foggy

Foggy is a Flutter app for encrypting and decrypting local files with a
password-derived key (PBKDF2-HMAC-SHA256 + AES-256-GCM). It keeps a local
history of operations and lets you share encrypted files as plain text.

## Features
- Password-based file encryption/decryption (AES-256-GCM, PBKDF2 600k iterations)
- Custom `.foggy` container format with versioned header
- Local history of encrypted/decrypted files (keys are only saved if you opt in)
- Material 3 theming, dark theme
- No network access — everything happens on-device

## Getting started
```bash
flutter pub get
flutter run
```

## Project layout
See `lib/` for the app source, organized into `core/` (crypto, storage,
theming, utilities) and `features/` (screens for each app flow).

## Docs
- `SECURITY.md` — threat model and cryptographic design notes
- `ENCRYPTED_FORMAT.md` — the `.foggy` binary container specification

## Building for release
1. Create `android/key.properties` (see `SECURITY.md`) and a release keystore.
2. Change `applicationId` in `android/app/build.gradle.kts` if you want your
   own id (currently `app.foggy.mobile`).
3. `flutter build appbundle --release`. A release build **fails** without
   `android/key.properties` (it is never signed with the debug key) and
   `targetSdk` is fixed to 36 (Google Play requirement). Build releases on a
   network that reaches the official Maven repositories: with
   `FOGGY_MIRRORS_FIRST=1` (unverified mirrors) a release build is refused
   unless you also set `FOGGY_ALLOW_MIRRORS_RELEASE=1`.
4. Run `flutter pub get` after pulling this revision (unused packages were
   removed from `pubspec.yaml`), then `flutter analyze` and `flutter test`.

## Tests
`flutter test` – the crypto tests use 600k PBKDF2 iterations in pure Dart and
take a few minutes.
