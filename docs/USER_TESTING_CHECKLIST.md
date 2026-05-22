# User Testing Checklist (iOS Simulator)

## Session goals
- Validate voice capture reliability.
- Validate extraction quality and task confidence.
- Validate edit + accept workflow usability.

## Pre-test setup
1. Launch iOS simulator.
2. Run app: `flutter run -d ios`.
3. Confirm microphone permission prompt appears and is handled.

## Test script
1. Tap **Start Voice Capture** and speak:
   - "Renew car rego next week and call council tomorrow"
2. Tap **Stop Listening**.
3. Verify:
   - Transcript appears in quick capture area.
   - Two suggested tasks are created.
   - Category/date inference is sensible.
4. Edit one suggestion and save.
5. Tap **Accept All Suggestions**.
6. Go to **Tasks** tab.
7. Verify accepted tasks persisted and display category + due date.
8. Restart app and confirm tasks remain.

## Feedback prompts for testers
- Was voice capture clear and understandable?
- Did generated tasks match your intent?
- Did “needs confirmation” badges help trust?
- Was edit flow obvious and fast?
- What was confusing or slow?

## Pass criteria (MVP)
- Capture flow succeeds without crash.
- Suggestion generation works for basic multi-intent phrases.
- At least one date inference works correctly.
- Accepted tasks persist across restart.
