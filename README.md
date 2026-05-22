# Life Inbox (Flutter MVP)

Life Inbox is a native-style mobile app MVP for life admin tasks.
It captures voice input, extracts task suggestions, supports edits, and saves accepted tasks locally.

## Why Flutter
- Single codebase for iOS now and Android later.
- Good speech-to-text plugin ecosystem.
- Fast iteration in simulator/emulator.

## Implemented MVP features
- **Inbox** with voice capture start/stop and transcript display.
- **Rule-based extraction** of task suggestions from transcript.
- **Date inference** for phrases like `today`, `tomorrow`, `next week`, and weekday names.
- **Category inference** (`Personal`, `Finance/Admin`, `Errands`, `Other`) via keyword rules.
- **Suggested action cards** with status badges and edit dialog.
- **Accept all suggestions** into persisted task list.
- **Tasks tab** showing accepted tasks from local storage.
- Placeholder tabs for Planner and Settings.

## Assumptions and rubber-duck notes
See `docs/ASSUMPTIONS_AND_RUBBER_DUCK.md`.

## Setup
1. Install Flutter SDK (stable) and Xcode for iOS simulator.
2. From repository root:
   - `flutter pub get`
   - `flutter run -d ios`

## Run tests
- `flutter test`

## iOS simulator user-testing checklist
Use `docs/USER_TESTING_CHECKLIST.md` while testing.

## Known limitations (MVP)
- Rule-based extraction can miss complex phrasing.
- No cloud sync/account system yet.
- Speech recognition quality varies by device/locale.

## Next milestones
1. Add per-task due date editor with date picker.
2. Add confidence scoring and better phrase segmentation.
3. Optional AI extraction backend for improved parsing.
4. Android-specific polish and release pipeline.
