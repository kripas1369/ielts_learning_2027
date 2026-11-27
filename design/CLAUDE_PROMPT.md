# Paste-ready prompt for Claude Code (Opus 5) — UI/UX build

Run Claude Code in the repo root and paste the block below. Do the passes in order; do not skip to screens before the kit exists.

---

## Session 1 — foundation + kit

```
You are the design director and UI engineer for a premium Flutter app: "Finland Citizenship Test 2027".
It is an offline-first citizenship exam-prep app with a secondary Finnish vocabulary module.
Target quality: a flagship App Store product. Native-feeling on iOS, correct on Android.

Read these first and treat them as binding:
  design/OWNERS.md        who owns which files
  design/DESIGN.md        the visual system (Lake & Snow)
  design/components.md    the component kit you must build
  design/navigation.md    routes, flows, presentation styles
  design/screens.md       screen-by-screen specs
  design/contracts.md     ViewState + callbacks you build against

Hard boundaries:
- You ONLY create/edit: lib/core/theme/**, lib/core/widgets/**,
  lib/features/*/presentation/screens/**, widgets/**, motion/**, state/** (fixtures only), design/**.
- You NEVER touch: lib/main.dart, lib/app.dart, lib/core/routing/**, lib/core/services/**,
  lib/data/**, lib/domain/**, lib/features/*/application/**, *_page.dart, lib/l10n/*.arb,
  pubspec.yaml, test/**, countries/**. Another engineer (Cursor) owns those.
- No business logic. No Hive, JSON, billing, ads, scoring, or repository imports.
- No Riverpod in your widgets. Screens are pure: they take a ViewState + callbacks.
- No hardcoded hex, paddings, font sizes, or radii. Tokens only.
- No English string literals in UI. Use l10n keys. If a key does not exist yet, wrap it in a
  clearly marked temporary helper and log the missing key in design/gaps.md.

If the Flutter project does not exist yet, STOP and write design/gaps.md saying you need Cursor to
run `flutter create` and provide the l10n scaffolding. Do not create the project yourself.

This session, deliver ONLY:
1. lib/core/theme/ — tokens (color, space, radius, typography, motion), AppTokens ThemeExtension,
   AppTheme.light(config)/AppTheme.dark(config) exactly per design/DESIGN.md hex values.
2. lib/core/widgets/ — the full kit in design/components.md, each with light/dark support,
   Semantics labels, 48pt minimum targets, and Reduce Motion handling.
3. A widget gallery screen (dev-only) that renders every component in every state so we can
   review the system visually before building screens.
4. design/DESIGN.md updated with anything you had to decide, and design/gaps.md for anything blocked.

Then run `flutter analyze` and report. Do not start feature screens in this session.
```

---

## Session 2 — the money screens

```
Continue the Finland Citizenship Test 2027 UI. Same boundaries as before (see design/OWNERS.md).

Build these screens against the fixture ViewStates in design/contracts.md, in this order:
1. AppTabScaffold (6 tabs per design/navigation.md) — hidden during sessions
2. HomeScreen — both the new-user and returning-user compositions, plus today-complete
3. QuestionScreen — the most important screen in the app. All AnswerOption states, explanation
   panel, source caption, audio button that disappears when unavailable, bilingual line,
   exam-minimal variant, correct/incorrect motion + haptic callbacks, Reduce Motion fallbacks
4. SessionResultScreen — score hero with count-up, streak line, varied congratulation by key
5. PaywallSheet — limit-reached and browse variants, price once, Maybe Later always visible,
   zero dark patterns

For every screen also implement: loading (skeletons), empty, error, offline, free vs premium.
Create fixtures in lib/features/*/presentation/state/*_fixtures.dart so each screen previews
standalone. Add each screen to the dev gallery with several fixture permutations.

Verify before reporting: light + dark, 320pt width, 720pt tablet width, text scale 200%,
long Finnish words (yhdenvertaisuus, kansalaisuushakemus) do not clip, French accents render.
Run `flutter analyze`, then summarise what you built and what is in design/gaps.md.
```

---

## Session 3 — practice, mock, review

```
Continue. Same boundaries.

Build: PracticeHubScreen, TopicsListScreen, MistakesScreen, SavedQuestionsScreen,
SearchScreen (+ filter chips), QuestionDetailScreen (read-only), ReviewListScreen,
NoteSheet, ReportSheet, MockHubScreen, MockIntroScreen, MockSessionScreen (exam styling,
question grid sheet, timer with tabular figures), SubmitConfirmDialog, MockResultScreen,
ExamSimulatorScreen, ExamDayScreen.

Follow design/screens.md sections C and D exactly. Every list needs an empty state written like
an adult wrote it. No ads on any session, mock, or result surface — only the hub banner slot.
```

---

## Session 4 — Finnish Basics + statistics

```
Continue. Same boundaries.

Build: LanguageBasicsDashboard (title comes from state.moduleTitle, never a hardcoded
"Finnish Basics" string), CategoriesScreen, CategoryDetailScreen, WordSheet, FlashcardsScreen,
VocabQuizScreen, ListeningScreen (mode absent entirely when listeningAvailable is false),
SpellingScreen (ä/ö must be easy to type), PhrasesScreen, MyWordsScreen, DifficultWordsScreen,
FinnishSearchScreen, FinnishResultScreen.

Then: StatsOverviewScreen, TopicPerformanceScreen, VocabularyProgressScreen,
AchievementsScreen, HistoryScreen. Charts are quiet StatBars — no rainbow palettes,
no chart library. Locked advanced blocks are visible but not nagging.

The Finnish headword must look typeset, like a language reference, not a list row.
```

---

## Session 5 — onboarding, settings, legal, polish

```
Continue. Same boundaries.

Build: SplashScreen, OnboardingFlow (4 pages, skip on every page, optional target-date step),
SettingsScreen and all sub-pages per design/screens.md section G, AboutScreen (full independent-
study disclaimer, content-kind explanation, readiness caveat), SourcesScreen, StudyGuideIndex,
StudyGuideArticle (reading measure ~68 characters), CountdownScreen, WeeklySummaryScreen,
MonthlySummaryScreen.

Then a full polish pass:
- accessibility audit: VoiceOver order, semantic labels, announced answer verdicts
- Reduce Motion audit: no shake, no count-up, no stagger
- tablet audit: 720pt max width, split views where design/navigation.md allows
- text scale 200% audit on Home, Question, Paywall, Settings
- dark mode audit: navy surfaces, no gray-on-black, accents still legible

Finish by writing design/qa-checklist.md results and design/gaps.md, then run `flutter analyze`.
```

---

## Review gate between sessions

After each session, before starting the next:

1. `flutter analyze` is clean
2. The dev gallery renders every new component/screen in light and dark
3. `design/gaps.md` lists every missing state field or l10n key
4. No file outside Claude's ownership list was modified (`git status` check)
