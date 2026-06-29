# Flutter stack

Consumer rules for engineering skills working on this repo.

## Project location

The Flutter application lives in `app/` at the repo root. Documentation, domain glossary, and planning artifacts stay outside `app/`.

## Platform

| Role | Platform | Command |
|------|----------|---------|
| **Dev / debug** | Flutter Web (Chrome) | `flutter run -d chrome` |
| **Production (Learner)** | Windows desktop | `flutter run -d windows` |
| **Production (optional)** | Android | `flutter run -d android` |
| **Out of scope** | Public web hosting, iOS, macOS, Linux | — |

Use Web during development for fast iteration. Verify each vertical slice on Windows before marking it done. ADR-0003.

## Architecture layers

| Layer | Responsibility |
|-------|----------------|
| **Presentation** | Flutter widgets — Home (Continue), Lesson flow, Settings |
| **Application** | Study queue assembly, Check passage logic, Progress gate |
| **Domain** | Pure Dart — Lesson, Progress record, Scheduled review scheduling |
| **Data** | Hive boxes for Progress record; JSON Lesson content from assets |
| **Assets** | `assets/lessons/` (content), `assets/audio/{voice_pack_id}/` (Lesson audio) |

## Dependencies (accepted)

- `flutter_riverpod` — state
- `hive` + `hive_flutter` — Progress record persistence (IndexedDB on web dev)
- `just_audio` — Lesson audio playback
- `file_picker` — Progress transfer export/import
- `record` — optional Pronunciation drill (verify on Windows; may defer on web dev)

## Build-time tooling (not in the app)

- VOICEVOX Engine via Docker on the developer machine
- Script under `tool/` reads Lesson JSON, calls VOICEVOX `/audio_query` + `/synthesis`, writes MP3 into `assets/audio/{voice_pack_id}/`

## Testing posture

- Domain and application logic: unit tests (pure Dart)
- Widget smoke tests for Continue → Lesson navigation (run on web in dev, confirm on Windows per slice)
- No tests that require VOICEVOX at CI time — use fixture audio files

## Read before coding

- `CONTEXT.md` — domain glossary
- `docs/adr/0001-flutter-local-app.md`
- `docs/adr/0002-voice-pack-assets.md`
- `docs/adr/0003-flutter-web-dev-runtime.md`

## Prerequisites

Install Flutter SDK: https://docs.flutter.dev/get-started/install/windows

Enable Web and Windows:

```bash
flutter config --enable-web
flutter doctor
```

First scaffold command (Issue 01):

```bash
flutter create app --platforms=web,windows,android
```

Daily dev loop:

```bash
cd app
flutter run -d chrome
```

Before closing a slice, smoke-test on Windows:

```bash
flutter run -d windows
```
