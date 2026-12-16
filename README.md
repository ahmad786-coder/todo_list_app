# Task Master — Flutter To-Do App

A complete, professional to-do app built with Flutter and Material 3.
Create tasks with categories, priorities and due dates; search, filter and
sort them; swipe to delete with undo. Everything is stored locally on the
device — no account, no internet needed.

## Features

- **Add / edit / delete tasks** — bottom-sheet form with validation
  (title required, minimum 3 characters), optional notes.
- **Complete toggle** — checkbox on every task, completed tasks are
  struck through.
- **Categories** — Personal, Work, Shopping, Health, Study, Other,
  each with its own icon and color.
- **Priority** — Low / Medium / High, color-coded chips
  (green / amber / coral).
- **Due dates** — date picker, friendly labels ("Due today",
  "Due tomorrow", "Due Fri, 20 Dec") and a red **overdue highlight**
  (border + warning chip) for unfinished past-due tasks.
- **Search** — live search across titles and notes.
- **Filters** — All / Active / Completed, plus per-category filtering.
- **Sorting** — newest, oldest, due date (no-date tasks last),
  priority, or title A–Z.
- **Swipe to delete with Undo** — restores the task at its original
  position.
- **Stats header** — total / done / remaining counts, completion
  progress bar and overdue count.
- **Clear completed** — one tap in the overflow menu.
- **Local persistence** — tasks and theme preference saved with
  `shared_preferences` (JSON). First launch seeds three sample tasks;
  deleting them all does not bring them back.
- **Light & dark theme** — Material 3, toggle in the app bar, drawer or
  profile page; your choice is remembered across restarts.
- **Empty states** — distinct screens for "no tasks yet" and
  "nothing matches your search/filters", with recovery actions.
- **Profile page** — avatar, task summary and theme setting.

## Screenshots

> Screenshots placeholder — add captures of the home screen (light and
> dark), the task form, and the profile page here, e.g.
> `docs/screenshots/home-light.png`, `docs/screenshots/home-dark.png`,
> `docs/screenshots/task-form.png`.

## Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install)
  (Dart SDK `^3.12.2`, as declared in `pubspec.yaml`)
- A device, emulator, or a desktop/web target

### Run

```bash
flutter pub get
flutter run
```

### Test

```bash
flutter test
```

### Build (examples)

```bash
flutter build apk        # Android
flutter build ios        # iOS (macOS + Xcode required)
flutter build web        # Web
```

## Tech

| Piece | Choice |
|---|---|
| UI | Flutter, Material 3 (`useMaterial3`), light + dark themes from a brand seed color |
| State | Plain `StatefulWidget` + `setState` (no state-management package needed at this size) |
| Persistence | `shared_preferences` — tasks serialised to JSON, theme flag |
| Dates | `intl` (`DateFormat`) + Material date picker |
| Tests | `flutter_test` — model/storage/query unit tests + widget tests |

## Project Structure

```
lib/
  main.dart                  App entry point; owns + persists theme mode
  home_page.dart             Main screen: stats, search, filters, sort, list
  profile_page.dart          Profile screen with summary + theme setting
  models/
    todo.dart                Todo model, TaskCategory, TaskPriority, JSON
  services/
    todo_storage.dart        SharedPreferences persistence (JSON encode/decode)
  logic/
    task_query.dart          Pure search/filter/sort + stats computation
  theme/
    app_theme.dart           Material 3 light/dark themes
  constants/
    colors.dart              Brand + semantic colors
    category_ui.dart         Icon/color mapping for categories & priorities
    responsive.dart          wp/hp/sp sizing helpers
  widgets/
    task_tile.dart           One task row (checkbox, chips, overdue state)
    task_form.dart           Add/edit bottom-sheet form with validation
    stats_header.dart        Total/done/remaining + progress card
    empty_state.dart         Reusable empty-state placeholder
    profile_icon.dart        Circular avatar
    to_do_list_item.dart     Back-compat re-export of task_tile.dart
test/
  todo_test.dart             Unit tests: model, storage, query, stats
  widget_test.dart           Widget tests: launch, add, validation, search,
                             toggle, filters, theme persistence
```

## How It Works

- `Todo` is immutable; edits go through `copyWith`. `toJson`/`fromJson`
  are tolerant of missing or legacy fields (including the original
  tutorial model's `todoText`), so old stored data never crashes the app.
- `TodoStorage.loadTasks()` returns `null` only when nothing has ever
  been saved — that is how the app seeds sample tasks on first launch
  but respects an intentionally empty list afterwards.
- Search/filter/sort/stats live in pure functions (`task_query.dart`)
  with no Flutter or I/O dependencies, which keeps them fully
  unit-testable.
- Every mutation (add, edit, toggle, delete, undo, clear completed)
  persists immediately.
