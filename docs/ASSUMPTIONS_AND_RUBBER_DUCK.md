# Assumptions + Rubber Duck Analysis

## Core assumptions
1. **Speech plugin behavior**
   - `speech_to_text` is available and works on iOS simulator/device with permissions.
   - App may receive partial transcript updates before final result.

2. **Date parsing scope**
   - MVP handles simple natural phrases only:
     - today, tomorrow, this week, next week
     - weekday names
     - `by d/m` format

3. **Task segmentation**
   - Multi-intent transcript split on commas, semicolons, new lines, and conjunction keywords (`and`, `then`).
   - This is heuristic and may over-split/under-split in complex sentences.

4. **Category inference**
   - Categories inferred by keyword matching with deterministic fallback to `Other`.

## Rubber duck notes (design reasoning)
- Why deterministic parser first?
  - Predictable behavior, no API dependency, fast local iteration for user testing.
- Why “needs confirmation” flag?
  - Helps users trust generated tasks when due date/title confidence is lower.
- Why accept-all plus per-item edit?
  - Keeps flow fast while preserving control over mistakes.
- Why local persistence now?
  - Ensures realistic usage across app restarts before adding accounts/sync.

## Edge cases considered
- Empty transcript -> no suggestions, clear UI message.
- Mic unavailable/permission denied -> friendly error string in header.
- Transcript with one short phrase -> task marked as needs confirmation.
- Date inferred in the past for `by d/m` -> roll to next year.

## Known limitations
- Locale-specific date expressions not fully supported.
- No recurring task inference.
- No NLP model for intent/entity extraction yet.

## Future improvements
- Add robust parser with confidence scoring.
- Add in-app debug panel to compare raw transcript vs extracted structure.
- Add telemetry (opt-in) for extraction correction patterns.
