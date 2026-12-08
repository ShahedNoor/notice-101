# AI usage log

Tool: Claude Code (Anthropic), used as a pair programmer. Every prompt is listed below
in order. The AI's work after each prompt is summarised under it.

---

### Prompt 1

> Help me build it

**Context given with the prompt:** the full assessment brief ("Notice 101" PDF, with
wireframes and mock data), plus a request to help build the take-home assessment
for the 10 Minute School Junior Product Engineer (Flutter) role.

**What the AI did:**
- Read the brief and wireframes, then set up the Flutter project with the required
  stack: flutter_riverpod + riverpod_annotation, go_router, dio, freezed,
  easy_localization, shared_preferences.
- Wrote the feature-first structure (`features/notices/{data,domain,presentation}`),
  the Dio mock adapter, the optimistic controller with rollback, the UI, translations,
  the theme and the tests.
- Ran `flutter analyze`, `dart format` and `flutter test`. Then ran the app in a
  browser to check every state by hand (skeleton, list, opened card, rollback
  snackbar, caught-up view, error + Retry, Bangla, dark mode).
- A bug found by hand during that check: with Riverpod 3, the error view never
  appeared after a reload, because Riverpod 3 keeps previous data. The fix was to
  check loading → error → data in that order on the screen.

---

<!-- Add each further prompt below, one by one, in the same format. -->
