# Solorise — Flutter

The same app, in Dart. Built for one thing above all: 60 frames a second on a
phone that is not new.

## Run it

```bash
flutter create solorise_flutter   # once, if the folder is empty
cd solorise_flutter
# copy in: lib/  pubspec.yaml  analysis_options.yaml  assets/
flutter pub get
flutter run
```

## Rules this port follows

- **No blur.** Blurs are the first thing to drop frames on a mid-range Android.
  Depth comes from borders and tone, not shadow.
- **`const` everywhere** it can be. A widget that never changes is never rebuilt.
- **One notifier.** `Store` is a single `ChangeNotifier`; screens read it through
  `StoreScope`. No provider tree, no rebuild storms.
- **`RepaintBoundary` around list rows**, so a tick repaints one row, not twenty.
- **Short, cheap animations**: 260 ms, `easeOutCubic`, only transform and opacity.
- **No images in lists.** Art lives on section headers, never inside a scrolling row.

## What is here (part 1)

| File | What it holds |
|---|---|
| `lib/theme/app_theme.dart` | colours, four type voices, the page curve |
| `lib/models/quest.dart` | a quest and its XP |
| `lib/data/store.dart` | the whole record, saved as it changes |
| `lib/widgets/pine_bar.dart` | the floating bar with the scan in the middle |
| `lib/widgets/quest_row.dart` | one row, repaint-isolated |
| `lib/screens/landing_screen.dart` | the first screen, animated once |
| `lib/screens/onboarding_screen.dart` | name, age, weight |
| `lib/screens/today_screen.dart` | the room you open first |

Next: gates, workout player, plan and kitchen, share cards, settings.
