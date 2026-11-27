# components.md — the shared kit

Build these **before** any screen. Everything lives in `lib/core/theme/` and `lib/core/widgets/`. No screen may invent a button, a card, or a progress bar.

Every component: light + dark, text scale 200%, VoiceOver label, 48pt minimum touch, tokens only.

---

## Foundation

### `AppTheme`
`AppTheme.light(config)` / `AppTheme.dark(config)`. Reads accent + surface tokens so a future country can rebrand without forking widgets. Exposes a `ThemeExtension` (`AppTokens`) carrying spacing, radius, motion, and semantic colors (`success`, `error`, `warning`, `softs`) that Material's `ColorScheme` does not cover.

Access pattern in widgets: `context.tokens.space.l`, `context.tokens.color.success`.

### `AppScaffold`
Safe-area aware page frame. Props: `title`, `largeTitle` (bool), `leading`, `actions`, `bottom` (e.g. ad slot), `scrollable`, `padding`. Applies canvas background and the 20/24 horizontal padding rule. Handles the large-title-collapses-on-scroll behavior on iOS-feeling hubs.

### `AppSection`
A titled block: optional title, optional trailing action, consistent `xl` vertical rhythm. Used instead of dropping raw `Column`s everywhere.

### `InsetGroup`
Grouped inset list container (iOS Settings energy): `surface`, `radius.lg`, hairline dividers between children, no dividers at the edges. Children are `InsetRow`s.

### `InsetRow`
Leading icon, title, optional subtitle, trailing (chevron / switch / value text / lock / badge), `onTap`. This is the workhorse for Settings, topics, categories, and saved lists.

---

## Actions

### `PrimaryButton`
Filled lake blue, `radius.md`, min height 52, `label` type, full-width by default. States: idle, pressed (`primaryPressed` + 0.98 scale), disabled (surfaceAlt + textTertiary), loading (inline 18pt indicator, label stays for width stability).

### `SecondaryButton`
Tonal: `primarySoft` fill, primary text. Same metrics.

### `GhostButton`
Text-only primary. Used for "Maybe Later", "Skip", inline actions.

### `DestructiveButton`
Error-colored, used only for reset progress.

### `IconActionButton`
44×44 circular hit area, icon 22, used for bookmark, audio, close, report.

---

## Question surface (the most important components)

### `QuestionStem`
Renders the question in `question` type with generous line height. Supports an optional bilingual second line (Finnish original above/below the gloss) in `body` + `textSecondary`. Never truncates. Optional inline tappable term spans when word-help is enabled.

### `AnswerOption`
Full-width, min height 60, `radius.lg`, hairline border, 16 padding, leading letter badge (A–D), label in `body`, wraps to multiple lines.

States, all of which must be distinguishable without color:

| State | Visual |
|---|---|
| idle | surface, hairline separator border |
| pressed | surfaceAlt |
| selected (pre-reveal) | `primarySoft` fill, primary 2px border, letter badge filled |
| correct | `successSoft` fill, success border, check icon, "Correct" semantic |
| incorrect | `errorSoft` fill, error border, cross icon, single shake |
| correct-but-not-chosen | success border only, subtle, no fill |
| disabled/locked | 40% opacity, no ripple |
| exam-minimal | selection ring only; no correctness colors until the exam ends |

### `ExplanationPanel`
Appears after the reveal with fade + 8pt rise. Contains verdict line (icon + word), explanation in `body`, optional related-vocabulary chips, optional "Practice similar" ghost action, and `SourceCaption` at the bottom.

### `SourceCaption`
`caption` + `textTertiary`, prefix icon, tappable if a URL exists. Truncates the URL, never the title.

### `AudioIconButton`
Speaker icon. **Renders nothing at all** when `audioAvailable == false`. Three visual states: idle, playing (animated bars, or static if Reduce Motion), unavailable (absent). Always labeled.

### `QuestionProgressHeader`
"Question 17 / 100" in `label` + `ExamProgressBar` beneath. In exam mode also shows the timer with tabular figures.

---

## Progress and status

### `ExamProgressBar`
Height 6, `radius.pill`, track `surfaceAlt`, fill `primary`. Animates value changes with `duration.base`. Determinate only.

### `RingProgress`
Used sparingly for readiness and daily completion. Stroke 8, rounded caps, animated sweep. Center slot for a number.

### `ReadinessMeter`
Band (`strong` / `keepPracticing` / `morePractice`) with dot + label + percentage, plus a mandatory `caption` disclaimer that this is an app-generated indicator and not a prediction of passing. Colors: success / warning / error, each also carrying a distinct icon.

### `StreakPill`
Compact pill: single small flame glyph + "12" + day label. Adult, not a fireworks show. Pulses once when the streak increments, and only then.

### `TodayStrip`
The Home habit module. Two labeled mini-progress rows (citizenship `7/10`, Finnish `3/5`) plus the streak pill on the trailing edge. Collapses to a single row if the language module is disabled by config.

### `StatBar`
Topic/category performance row: name, percentage, horizontal bar. Bars use one accent; weak areas get a subtle warning tint, never a rainbow.

### `CountdownHero`
Big `display` number, unit label beneath, exam name above. Optional very subtle vertical wash background. Handles the "date not confirmed" case with configured copy instead of a fake number.

### `ScoreHero`
Mock/daily result hero: animated count-up percentage in `display`, raw `82 / 100` beneath in `number`, then a verdict line.

---

## Content cards

### `TopicRow`
Name, question count, accuracy %, thin progress bar, trailing lock when gated. Used for both citizenship topics and vocabulary categories.

### `VocabHeroCard`
The Finnish word as `titleXL` (the hero — it must look typeset, not like a list item), gloss in `body` + `textSecondary`, pronunciation in `caption`, audio button, example sentence in a quiet quote block, mastery indicator, save toggle.

### `FlashcardFace`
Front: headword centered, tap hint. Back: gloss, example, audio. Flip is a crossfade + slight rotation, instant under Reduce Motion. Bottom actions: "Didn't know" / "Know".

### `PhraseRow`
Finnish phrase in `bodyStrong`, gloss in `body` `textSecondary`, audio button trailing.

### `AchievementTile`
Icon, title, one-line description, locked (desaturated + subtle) vs unlocked. Grid of these — quiet, not a game map.

### `PaywallBenefitRow`
Check glyph + benefit text. No hype styling, no gradient text.

### `PremiumBadge`
Small pill, `primarySoft` fill, "Premium". Never animated.

---

## Feedback and structure

### `EmptyState`
Icon (line-art, restrained), one adult sentence, optional primary action. Examples: "You haven't made any mistakes yet." / "Complete your first practice session to see your statistics."

### `ErrorState`
Calm sentence + retry. Never shows raw exceptions.

### `Skeleton`
Shimmer-free (or extremely subtle) placeholder blocks for list loading. Static under Reduce Motion.

### `BottomSheetFrame`
Rounded `radius.xl` top, grabber, optional title row with close, safe-area padded content, scrollable body. Used by paywall, word detail, report, filters.

### `ConfirmDialog`
Platform-adaptive. Variants: neutral (submit exam) and destructive (reset progress).

### `SearchField`
Rounded `surfaceAlt` field, leading magnifier, clear button, instant filtering, no submit button.

### `FilterChipRow`
Horizontally scrollable chips for topic/difficulty/status filters. Selected chip uses `primarySoft` + primary text, not a solid blue blob.

### `AdBannerSlot`
Reserves **zero** height when premium or offline; otherwise a fixed-height container with a hairline top separator. No layout jump when an ad fails to load.

### `SectionDivider`
Hairline with correct inset (aligned to text, not the screen edge) inside grouped lists.
