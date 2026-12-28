# Durelle Agent Guide

## Commands
- Analyze: `flutter analyze`
- Test: `flutter test`
- Run: `flutter run`
- Build APK: `flutter build apk`

## Project notes
- Flutter app (Riverpod 3.x). Use `Notifier`/`NotifierProvider`; avoid legacy `StateNotifierProvider`.
- Main code: `lib/` (`data/`, `features/`, `playback/`, `ui/`).
- User-facing product/UI work: load the `product-design` skill.
- Keep UI copy in French; do not expose raw exceptions as the only user-facing error.
- Live streams resolve via huhu.bz and may be plain HTTP; VOD resolves via huhu.bz + TMDB metadata.