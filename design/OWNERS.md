# OWNERS — who edits what

Finland Citizenship Test 2027. Two studios, one repo, **zero shared files**.

- **Claude Code (Opus 5)** = design director + UI engineer. Owns everything the user sees.
- **Cursor** = principal engineer. Owns everything the app remembers, calculates, unlocks, or persists.

If a file is not listed as yours, do not edit it. Open a note in `design/gaps.md` instead.

---

## Claude Code owns

```
lib/core/theme/**              tokens, ThemeData light+dark, text theme, component themes
lib/core/widgets/**            shared component kit
lib/features/*/presentation/screens/**
lib/features/*/presentation/widgets/**
lib/features/*/presentation/motion/**
lib/features/*/presentation/state/**   UI-side fixture ViewStates until Cursor supplies real ones
design/**                      all specs
```

## Cursor owns

```
lib/main.dart, lib/app.dart
lib/core/routing/**
lib/core/services/**           audio, tts, haptics, sfx, notifications, ads, premium, billing, ai, analytics
lib/core/storage/**  lib/core/error/**  lib/core/utils/**
lib/data/**  lib/domain/**
lib/features/*/application/**  Riverpod providers + real ViewState
lib/features/*/presentation/*_page.dart    glue only
lib/l10n/*.arb
countries/finland/**  (or assets/data/**)
tool/**  test/**  pubspec.yaml
```

---

## The contract

Claude screens are **pure**. Signature is always:

```dart
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.state, required this.onStartToday, ...});
  final HomeViewState state;
  final VoidCallback onStartToday;
}
```

- No `ref.watch` in a screen or widget owned by Claude.
- No Hive, JSON, billing, ads, repositories, or scoring imports.
- No hardcoded hex, padding numbers, or font sizes — only tokens from `lib/core/theme/`.
- No English string literals in UI. Use `l10n.someKey`. If the key does not exist yet, add it to `design/gaps.md` and use a clearly marked `TODO_L10N('...')` helper.
- Premium, correctness, locks, and progress are **given** in state. The UI renders them and calls a callback. It never decides them.

Cursor pages are **glue**:

```dart
class HomePage extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(homeViewProvider);
    return HomeScreen(state: state, onStartToday: () => ref.read(...).startToday());
  }
}
```

---

## Working order per phase

1. Cursor writes/updates the ViewState contract
2. Claude implements the screen against fixtures
3. Cursor swaps fixtures for real providers
4. Claude does a visual pass on real data (empty, long Finnish words, large text, dark)
5. Nobody starts the next phase until `flutter analyze` + `flutter test` pass and the screen looks finished

Do not run both agents on the same files in the same session.

---

## Scope right now

**Finland only.** UK, Australia, Netherlands, TestCountry, extra flavors, and a Melos multi-app split are on hold. Keep code country-generic anyway: no `if (finland)` in widgets, price and exam date come from config, the vocabulary module is `LanguageBasics` with its title supplied by state.
