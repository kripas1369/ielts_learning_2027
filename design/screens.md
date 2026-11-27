# screens.md — every screen, in build order

Each entry: purpose, layout top-to-bottom, states, and the motion/accessibility notes that matter. All copy comes from `l10n`. All numbers come from state.

Build order is the order below.

---

## A. Shell

### A1. Splash
Centered flag mark + app name in `title`, exam year in `caption` `textTertiary`. No spinner unless load exceeds ~300ms, then a slim determinate-looking bar. Fades to destination. **No ads, ever.**

### A2. Onboarding
Four pages, full-bleed, generous whitespace, one illustration-free hero mark per page. `Skip` as a `GhostButton` top-trailing on every page. Page indicator dots, not a progress bar.

1. Prepare for Finland Citizenship Test 2027
2. Practice — learn by topic, improve weak areas
3. Improve your Finnish — everyday words and phrases
4. Track progress — know when you're ready

Then an optional target-date step: a date picker row plus "I'll decide later" ghost action. Final CTA: Start Preparing.

States: none needed beyond page index. Must be fully swipeable and screen-reader navigable.

### A3. Tab shell
Six tabs per `navigation.md`. Selected tab: primary icon + primary label. Unselected: `textTertiary`. Hairline top separator. Hidden during sessions and results.

---

## B. Home

### B1. Home — new user
- Header: small flag mark, exam name in `title`, year in `caption`
- One calm hero block: "Start your preparation" + `PrimaryButton`
- One secondary row: browse topics
- **No zeros.** No empty charts, no `0 %` readiness, no fake streak

### B2. Home — returning user
Top to bottom, and nothing more:
1. Header (exam name, year, `PremiumBadge` if premium)
2. Greeting line + personalized headline from state (weakest topic, welcome back, or strong performance)
3. `TodayStrip` — citizenship progress, Finnish progress, streak
4. Hero action: Today's Challenge (or Continue Practice if today is already done)
5. `RingProgress` or compact readiness row → tapping opens Statistics
6. Quick row: Mock Exam · Finnish Basics
7. One recommendation sentence with a reason ("Your accuracy in Government is 64%") + action
8. Countdown compact row → `/home/countdown`
9. Secondary links: Study Guide, Weekly summary

Never more than one hero. Never a wall of equal cards. Never ads.

States: new / returning / today-complete / offline (hide nothing, just don't show ad slot) / premium.

Motion: progress bars animate on first appearance only; streak pill pulses only if it changed today.

### B3. Countdown
`CountdownHero`, exam name, optional personal target row, one line of context ("Your plan: about 15 questions per day"), CTA to start today's session. Handles unconfirmed exam date with configured copy.

### B4. Weekly / monthly summary
Title, period label, a 4–6 item metric grid (`number` type), one improvement sentence, topic movers list, done button. Empty state if there is no history yet.

---

## C. Question experience

### C1. Question player (used everywhere)
1. Top bar: close (confirm-exit), `QuestionProgressHeader`, trailing bookmark + overflow (report, note)
2. Optional image with alt text, max 40% of viewport height, rounded `radius.lg`
3. `QuestionStem` + `AudioIconButton`
4. Optional bilingual line
5. Four `AnswerOption`s
6. After answer: `ExplanationPanel`, then a sticky bottom `PrimaryButton` (Next / Finish)

Rules: options are locked after answering. The user must never be unsure whether they were right. In fast mode the panel is condensed but the verdict is still explicit. Word-help spans only when state allows.

Motion: correct scale + check; incorrect single shake; panel fade+rise; all instant under Reduce Motion.

Accessibility: after reveal, announce the verdict; option semantics include letter, text, and state.

### C2. Practice hub
- `SearchField` row (opens `/practice/search`)
- Hero: 5 Minutes Today
- `InsetGroup` of modes: Smart Practice, By Topic, Continue, Saved, Mistakes, Random (lock), Difficult (lock)
- Each row shows a one-line rationale, not just a name
- Banner ad slot at the bottom for free users

### C3. Topics list
`TopicRow` list from state: name, count, accuracy, progress, lock. Optional filter chips (all / weak / unseen). Empty state if content failed to load.

### C4. Session result (practice / daily / Finnish)
`ScoreHero` → accuracy → counts (correct / incorrect / skipped) → streak line if it changed → weakest-area sentence → actions: Continue practicing, Review answers, Done. Varied congratulation text chosen by state, never the same message twice in a row. Subtle celebration for high scores; no confetti storm.

### C5. Review list
Compact rows: question stem (2 lines max), verdict icon, topic. Tap → question detail in read-only mode with the user's answer and the correct one both marked.

### C6. Question detail (read-only)
Same visual language as the player but no interaction: stem, options with markings, explanation, source, note field, bookmark, report.

### C7. Search
`SearchField` + `FilterChipRow` (topic, difficulty, bookmarked, unseen, previously wrong) + results list + no-results empty state. Instant, offline.

### C8. Mistakes (Mistake Bank)
Header: count + one-line framing. `PrimaryButton` "Practice Mistakes". List of mistake rows: stem, topic, your answer vs correct answer, mastery progress dots. Empty state: "You haven't made any mistakes yet." — genuinely congratulatory, not gray.

### C9. Saved questions
Same list pattern, with a practice CTA and an empty state explaining the bookmark icon.

### C10. Note editor
Bottom sheet: title, multiline field, save/cancel. Private, local, no login prompts.

### C11. Report issue
Bottom sheet: reason list (incorrect answer, translation, typo, outdated, ambiguous), optional comment, submit. Confirmation is a quiet inline success, plus a share action. Never claims it was sent to a server.

---

## D. Mock exam

### D1. Mock hub
Free: one available mock card + a locked row for more. Premium: list of mock configurations + simulator + exam-day entries. Shows best score and average if history exists, otherwise an empty state.

### D2. Mock intro
Exam name, question count, duration, rules in three short lines, disclaimer caption, `PrimaryButton` Start. Warn once that the timer runs continuously.

### D3. Mock session
Question player in exam styling: no correctness colors, no explanations, timer in the header with tabular figures, prev/next navigation, a question-grid sheet for jumping, and a persistent Submit action. Answered/unanswered are visible in the grid.

### D4. Submit confirmation
Dialog: answered count, unanswered count, confirm / cancel.

### D5. Mock result
`ScoreHero` count-up → correct / incorrect / unanswered → `ReadinessMeter` with disclaimer → strongest topics → weakest topics with a practice CTA → Review answers → Done. No ads, no interstitial, no upsell takeover here.

### D6. Exam simulator (premium)
Same as D3 with even less chrome: count, timer, options, next. Nothing tappable that isn't the exam.

### D7. Exam-day mode (premium)
A calm hub: checklist rows (documents, timing, location reminders — all from content, no legal advice), quick weak-topic review, then start full mock. Minimal, serious, ad-free.

---

## E. Finnish Basics

### E1. Dashboard
1. Header with module title **from state** (Finnish Basics)
2. Today's Finnish hero: `6 / 10` + start
3. Progress row: words learned / mastered / learning
4. Streak pill
5. `InsetGroup` of modes: Flashcards, Quiz, Listening, Spelling, Phrases, My Words, Difficult Words, Smart Review
6. Categories preview (horizontal) → all categories
7. Search entry
8. Banner slot for free users

### E2. Categories / category detail
`TopicRow` pattern with lock for gated categories. Detail shows word rows and a practice CTA.

### E3. Word sheet / word detail
`VocabHeroCard` content in a sheet: headword, gloss, pronunciation caption, audio, example quote, mastery, save toggle, "practice this word" action. Opens from lists and from in-question word help.

### E4. Flashcards
Full-screen `FlashcardFace`, progress header, tap to reveal, then Didn't know / Know. Swipe is a bonus, never the only way. Direction toggle (Finnish→gloss / gloss→Finnish) in the header.

### E5. Vocabulary quiz
Reuses `AnswerOption` styling: "What does *kiitos* mean?" with four glosses, or reversed. Same feedback rules as the citizenship player.

### E6. Listening
Large `AudioIconButton` as the hero, replay control, then four options. If neither bundled audio nor TTS is available, the mode is not offered at all — never a dead play button.

### E7. Spelling
Audio hero, single-line input with a Finnish-friendly keyboard, submit, then character-level correct/incorrect feedback and the correct spelling. Diacritics (ä, ö) must be easy to enter and never mangled.

### E8. Phrases / phrase category
`PhraseRow` list grouped by category, audio per row, practice CTA.

### E9. My Words / Difficult Words
Saved and low-confidence lists with practice CTAs and clear empty states.

### E10. Finnish search
Matches Finnish and gloss language. Grouped results, instant, offline.

### E11. Finnish session result
Same shell as C4, with words-learned framing and streak contribution.

---

## F. Statistics

### F1. Stats overview
Overall accuracy (hero number), questions completed, mock count, best score, average, study days, current/longest streak. Then `StatBar` topic performance, a "Focus on these topics" block, and a compact achievements strip. Advanced blocks show a lock affordance for free users — visible but not nagging.

Empty state: "Complete your first practice session to see your statistics."

### F2. Topic performance detail
Sorted `StatBar` list with counts and last-practiced info, plus per-topic practice CTA.

### F3. Vocabulary progress
Words learned / mastered / learning, accuracy, category bars, "Focus on Government vocabulary" line.

### F4. Achievements
Grid of `AchievementTile`. Unlock is a subtle scale + haptic, once, never a modal celebration.

### F5. History
Reverse-chronological sessions: date, kind, score, duration. Grouped by week.

---

## G. Settings and legal

### G1. Settings root
`InsetGroup`s in this order:
- Preparation: daily goal, target date, fast mode, bilingual practice
- Language: UI language, question language
- Appearance: theme
- Notifications: enable, time, frequency
- Sound & feedback: sounds, haptics, autoplay audio
- Premium: status, restore purchase, manage
- Data: export progress, import progress, reset progress (destructive)
- About: about, sources, privacy, terms, support, content version, app version

### G2. Language
Radio-style rows: English, Suomi, Français. Each row shows its name in its own language. Selection applies immediately.

### G3. Notifications
Master switch, time picker, frequency (daily / weekdays / custom / off), and a plain-language line about what will be sent. Permission is only requested when the master switch is turned on.

### G4. Daily goal
Options 5 / 10 / 20 / 30 with a recommended marker driven by state.

### G5. Backup
Export progress, import progress, and one caption explaining that this is local and contains no personal data.

### G6. About
Independent-study disclaimer in full, content-kind explanation (practice vs based-on-official-material), readiness caveat, pronunciation caveat, app + content versions, support link.

### G7. Sources
List of authoritative references with titles and links.

---

## H. Premium

### H1. Paywall (sheet)
Two variants sharing one layout:
- **Limit reached:** headline acknowledges what they finished
- **Browse:** headline invites the full preparation

Then: benefit rows (questions, unlimited mocks, all topics, Finnish Basics, advanced statistics, smart practice, exam simulator, no ads), price **once** from config, "One-time purchase · Lifetime access", `PrimaryButton` unlock, `GhostButton` Maybe Later, restore link, terms/privacy captions.

Forbidden: countdown timers, fake scarcity, guilt copy, hidden dismiss, price repeated three times.

### H2. Purchase states
In-flight (button loading, sheet not dismissible), success (quiet confirmation + premium badge appears), failure (calm explanation + retry + restore), already-owned (restore success).

---

## I. Study guide

### I1. Guide index
Search + article list grouped by theme, with a caption that this supplements official material.

### I2. Article
Reading-optimized: `titleXL`, `body` with generous measure (max ~68 characters), subheadings, source list at the end, and a "practice this topic" CTA.
