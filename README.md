# Notice 101

A small notice board on a single screen, built for the 10 Minute School
**Junior Product Engineer (Flutter)** assessment.

Students see their notices, and unread ones stand out. Tapping a notice opens it in
place and marks it read straight away. If the save fails, the notice goes back to
unread and a snackbar offers **Retry**.

## Download

Android APKs are on the [v1.0.0 release](https://github.com/ShahedNoor/notice-101/releases/tag/v1.0.0):

- [`notice-101-v1.0.0.apk`](https://github.com/ShahedNoor/notice-101/releases/download/v1.0.0/notice-101-v1.0.0.apk): the release build.
- [`notice-101-v1.0.0-debug-menu.apk`](https://github.com/ShahedNoor/notice-101/releases/download/v1.0.0/notice-101-v1.0.0-debug-menu.apk): a profile build with **⋮ → Debug switches**, to show the error, empty and save-failed states.

## How to run

Requirements: the latest stable Flutter (built with Flutter 3.50 / Dart 3.14).

```bash
flutter pub get
dart run build_runner build   # only if you change a freezed/riverpod file
flutter run
```

Generated files (`*.g.dart`, `*.freezed.dart`) are committed, so `flutter run`
works straight after `pub get`.

Checks:

```bash
flutter analyze   # no issues
dart format .     # formatted
flutter test      # 14 tests
```

### Showing every state

| State | How to see it |
| --- | --- |
| Loading (skeleton) | Every load waits 5 seconds, so the skeleton is always visible on start. |
| Empty | ⋮ → *Debug switches* → "Return an empty list on the next load", then pull to refresh. You can also comment out the response line in `mock_notices_adapter.dart`, as the brief asks. |
| Error | Turn off Wi-Fi/mobile data and start the app (or pull to refresh). Or use ⋮ → *Debug switches* → "Fail the next load" → "Reload notices now". |
| Save failed (rollback) | ⋮ → *Debug switches* → "Fail the next save", then tap an unread notice. |
| "You're all caught up" | Tap **Mark all read**, then the **Unread** chip. |

Each debug switch affects only the **next** call and then turns itself off, so there
are no random errors. The debug menu appears in debug and profile builds, not in release builds.

## Features

**Must have**
- Fetches notices through a repository from a mock API (local JSON, answered after 5 s).
- All / Unread filter chips and an unread-count badge. Pull to refresh.
- Optimistic mark-as-read when you open a notice, and **Mark all read**. Both roll back
  if the save fails. In-flight ids are tracked, so a double tap cannot fire two saves.
- Tapping a notice expands it in place. There is no separate detail screen.
- Read state survives an app restart (`shared_preferences`).
- Loading skeletons, empty views and an error view with Retry.
- English and Bangla with `easy_localization`, including Bangla digits ("১০ ঘণ্টা আগে").
- Light and dark mode. Colours and spacing come from the theme.

**Bonus**
- Category filter chips (Exams, Classes, General).
- Swipe a card to mark it read or unread, with **Undo**.
- An attachment chip when a notice has a link.

**Unread is clear without colour:** unread cards have a bold title, a dot plus a
"New" text label, and a thicker border. Read cards fade back (lower opacity). Screen
readers hear "Unread notice" / "Read notice".

## Project structure

```
lib/
  main.dart                  composition root (ProviderScope overrides)
  app.dart                   MaterialApp.router, theme, locales
  core/
    debug/                   one-shot debug switches
    l10n/                    Bangla digits helper
    router/                  go_router
    storage/                 SharedPreferences provider
    theme/                   palette, spacing ThemeExtension, theme mode
  features/notices/
    domain/                  Notice, NoticeFeed, NoticeFilter, repository contract
    data/                    DTOs, Dio API, mock server + Dio adapter, local read store
    presentation/            controller, screen, widgets
assets/
  mock/notices.json          12 notices in English and Bangla
  translations/{en,bn}.json  all user-facing text
```

The screens never import the data layer. The domain declares
`noticesRepositoryProvider`, and `main.dart` binds it to the data implementation
with a `ProviderScope` override.

## Key decisions

- **Mock API as a Dio `HttpClientAdapter`.** The app makes real Dio requests
  (`GET /notices`, `GET /notices?filter=unread`, `POST /notices/{id}/read`,
  `POST /notices/read-all`). A small in-memory `MockNoticesServer` answers them.
  Swapping in a real backend means removing one line (the adapter). The repository,
  controller and UI would not change.
- **The server keeps read flags in memory; the device keeps them on disk.** After
  a successful read, the next GET returns the new state. On restart the mock server
  forgets, so the repository applies the saved flags on top of the response.
- **Optimistic updates live in one controller.** `NoticesController` changes the list
  first, then saves, and reverts the exact ids it changed if the save fails. The UI
  only gets back `true`/`false` and shows a friendly snackbar, never a raw error.
  `NoticesFailure` is the only error type outside the data layer.
- **Pull to refresh never wipes the list.** If a refresh fails, the current notices
  stay on screen with a snackbar. The full error view appears only when there is
  nothing to show.
- **Riverpod 3 details:** automatic provider retry is turned off
  (`ProviderScope(retry: ...)`) so the error state is visible and the user decides
  when to retry. Riverpod 3 also keeps previous data while reloading, so the screen
  checks *loading → error → data* in that order.
- **Filtering happens on the client.** All notices are fetched once (5 s delay), and
  switching chips is instant. The API still supports `?filter=unread`, and it is
  tested.
- **Fresh-looking dates.** The seed keeps the brief's `published_at` time of day and
  adds a `day_offset`. The mock server turns these into full timestamps relative to
  today, so "2 h ago" and "Yesterday" always look realistic. No notice is ever dated
  in the future.
- **Material from `package:material_ui`.** Flutter 3.50 moved Material out of the SDK,
  so the app imports `material_ui` and passes its localization delegates next to
  easy_localization's.
- **Connectivity check in the mock.** On mobile, the adapter does a quick DNS lookup
  before answering. With the internet off, requests fail like a real API would, which
  is how the brief asks to show the error state. This check is skipped on web.

## What I cut

- **A real connectivity listener** (e.g. `connectivity_plus`) that retries
  automatically when the connection comes back. Retry is manual, as the brief asks.
- **Widget and golden tests.** The tests cover the controller (optimistic update,
  rollback, double-tap guard, refresh, retry) and the repository with the mock API
  (filters, persistence across restart, one-shot failures). The UI was checked by
  hand in light, dark, English and Bangla.
- **Opening attachment links.** The chip shows that a link exists, but tapping it does
  nothing (no `url_launcher`), to keep the scope small.
- **A bundled Bangla font.** Phones use the system Bangla font. On web, Bangla chip
  labels can look cut off on a cold start until the fallback font loads.

## With more time

- Widget tests for each state, and golden tests for light/dark and en/bn.
- Retry automatically when the connection returns, and show an offline banner.
- Pagination, and a real `server_time`-based "new since last visit" marker.
- Queue failed saves and sync them in the background instead of only rolling back.
- Bundle Noto Sans Bengali for consistent Bangla rendering on every platform.

## Screenshots and recording

Screen recording (30 seconds): [`docs/recording.mp4`](docs/recording.mp4)

| Loading | Notices | Notice opened |
|---|---|---|
| <img src="docs/screenshots/01-loading.png" width="240"> | <img src="docs/screenshots/02-list.png" width="240"> | <img src="docs/screenshots/03-opened.png" width="240"> |

| Save failed (rolled back) | All caught up | Couldn't load |
|---|---|---|
| <img src="docs/screenshots/04-save-failed.png" width="240"> | <img src="docs/screenshots/05-caught-up.png" width="240"> | <img src="docs/screenshots/06-error.png" width="240"> |

| No notices yet | Bangla | Light theme |
|---|---|---|
| <img src="docs/screenshots/07-empty.png" width="240"> | <img src="docs/screenshots/08-bangla.png" width="240"> | <img src="docs/screenshots/09-light.png" width="240"> |

## AI usage

AI tools were used, as the brief allows. Every prompt is listed one by one in
[`AI_PROMPTS.md`](AI_PROMPTS.md).
