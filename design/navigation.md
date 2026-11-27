# navigation.md — complete flow + route map

UI-side navigation contract. Claude Code builds the shells, transitions, and presentation style. Cursor registers the actual `go_router` routes and guards, using exactly these names.

---

## 1. Top-level structure

```mermaid
flowchart TB
  Splash[Splash]
  Onboard[Onboarding]
  Shell[Tab shell]
  Splash -->|first launch| Onboard
  Splash -->|returning| Shell
  Onboard --> Shell
  Shell --> Home
  Shell --> Practice
  Shell --> Mock
  Shell --> Finnish
  Shell --> Stats
  Shell --> Settings
```

- **Splash:** logo mark + app name, no ads, no spinner if load is under ~300ms. Fades into the destination.
- **Onboarding:** shown once. Skippable from page 1. Never shown again after completion.
- **Tab shell:** persistent bottom bar, six tabs, each with its own navigator stack so tab state survives switching.

---

## 2. Tabs

| Tab | Route | Icon intent |
|---|---|---|
| Home | `/home` | house |
| Practice | `/practice` | layered cards |
| Mock Exam | `/mock` | timer/clipboard |
| Finnish | `/finnish` | speech/character mark |
| Statistics | `/stats` | chart |
| Settings | `/settings` | gear |

Rules:
- Six tabs is the maximum. Labels stay visible; on narrow phones (<340pt) shrink label to `caption` rather than hiding it.
- Tapping the active tab scrolls its root to top; long-press does nothing (no hidden gestures).
- The tab bar is **hidden** during: onboarding, question sessions, mock sessions, exam mode, and any full-screen result. Those are pushed above the shell.

---

## 3. Full route table

```
/splash
/onboarding

/home
/home/countdown
/home/daily                      → session (fullscreen)
/home/daily/result               → fullscreen result
/home/weekly-summary
/home/monthly-summary

/practice
/practice/topics
/practice/topics/:topicId        → session
/practice/smart                  → session
/practice/continue               → session
/practice/quick                  → session  (5 Minutes Today)
/practice/random                 → session  (premium)
/practice/difficult              → session  (premium)
/practice/saved
/practice/saved/session          → session
/practice/mistakes
/practice/mistakes/session       → session
/practice/search
/practice/question/:id           → single question detail (from search/mistakes/saved)
/practice/session/result         → fullscreen result

/mock
/mock/intro/:mockId
/mock/session/:mockId            → fullscreen, tab bar hidden
/mock/result/:attemptId          → fullscreen
/mock/result/:attemptId/review   → review list → question detail
/mock/simulator                  → premium, fullscreen
/mock/exam-day                   → premium, fullscreen hub (checklist + full mock)

/finnish
/finnish/today                   → session
/finnish/flashcards
/finnish/quiz                    → session
/finnish/listening               → session
/finnish/spelling                → session
/finnish/phrases
/finnish/phrases/:categoryId
/finnish/categories
/finnish/categories/:categoryId
/finnish/my-words
/finnish/difficult
/finnish/search
/finnish/word/:wordId            → detail sheet or page
/finnish/result                  → session result

/stats
/stats/topics
/stats/vocabulary
/stats/achievements
/stats/history

/settings
/settings/language
/settings/notifications
/settings/daily-goal
/settings/audio
/settings/appearance
/settings/backup
/settings/about
/settings/sources
/settings/privacy
/settings/terms

/study-guide
/study-guide/:articleId

/premium                         → modal sheet, presented from anywhere
```

---

## 4. Presentation style

| Kind | Style |
|---|---|
| Tab root | no transition |
| Detail push | platform slide (Cupertino on iOS, fade-through on Android) |
| Session start (practice/daily/mock/finnish) | fullscreen push, tab bar hidden, `duration.base` |
| Session result | fullscreen, no back gesture to the session; only forward actions |
| Paywall | bottom sheet, draggable, dismissible, rounded `radius.xl` |
| Word detail | bottom sheet (medium detent feel) |
| Report issue | bottom sheet |
| Submit confirmation | platform dialog |
| Reset progress | destructive platform dialog |

Back behavior:
- Inside a session, back opens a **confirm exit** dialog if progress would be lost; otherwise it just leaves.
- On a result screen, back goes to the hub the session started from, never back into the finished session.
- Android hardware back is honored everywhere and matches the on-screen back.

---

## 5. Core flows

### 5.1 First launch

```mermaid
flowchart LR
  A[Splash] --> B[Onboarding 1 Prepare]
  B --> C[2 Practice]
  C --> D[3 Improve your Finnish]
  D --> E[4 Track progress]
  E --> F[Optional target date]
  F --> G[Home empty state]
  B -.skip.-> G
```

Home for a brand-new user shows one CTA: start your first practice. No fake stats, no zeros everywhere.

### 5.2 Daily challenge (the habit loop)

```mermaid
flowchart LR
  H[Home Today card] --> S[Question 1..N]
  S --> S2[Answer + explanation]
  S2 --> S
  S --> R[Daily result]
  R --> C1[Continue practicing]
  R --> C2[Review answers]
  R --> C3[Done → Home]
```

Result shows score, accuracy, streak (animated only if it increased today), and a varied congratulation message chosen by state.

### 5.3 Practice session (shared by topic / smart / continue / quick / saved / mistakes / random / difficult)

```
Hub → session → question player (loop) → session result → hub
```

Question player loop: read → answer → feedback + explanation + source → optional "Practice similar" → next. In fast mode, feedback is briefer but never skipped entirely.

### 5.4 Mock exam

```mermaid
flowchart LR
  M[Mock hub] --> I[Intro: count, timer, rules]
  I --> Q[Timed session]
  Q --> D{Submit?}
  D -->|confirm| RS[Result]
  D -->|cancel| Q
  RS --> RV[Review answers]
  RS --> HB[Back to hub]
```

Timer visible but calm. No ads anywhere in this flow. Free users see the single free mock; further mocks route to `/premium`.

### 5.5 Exam simulator / exam-day (premium)

Same skeleton as mock, but chrome is stripped to question, count, timer, options, next. No explanations until the end, no bookmarking prompts, no word-help. Exam-day adds a checklist hub before starting.

### 5.6 Finnish Basics

```mermaid
flowchart LR
  F[Finnish dashboard] --> T[Today's words]
  F --> FC[Flashcards]
  F --> QZ[Quiz]
  F --> LI[Listening]
  F --> SP[Spelling]
  F --> PH[Phrases]
  F --> MW[My Words]
  F --> SE[Search]
  T --> RES[Finnish result]
  FC --> RES
  QZ --> RES
  LI --> RES
  SP --> RES
```

Any word row or headword opens the word sheet (meaning, pronunciation, example, listen, save).

### 5.7 Word help inside a question

Tap a marked Finnish term → word sheet → close → return to the exact same question state. **Never** available in simulator/exam-day, and it must never hint at which option is correct.

### 5.8 Paywall triggers

Reached from: locked topic row, second mock attempt, premium practice mode, vocabulary beyond the free limit, advanced statistics, exam simulator, and a quiet entry in Settings.

Always a sheet. Always has "Maybe Later" visible without scrolling. Never blocks the user from returning to what they were doing.

### 5.9 Search

Practice search filters questions (topic, difficulty, bookmarked, unseen, previously wrong). Finnish search matches Finnish and the gloss language. Both are offline and instant; show a friendly no-results state, never a spinner-forever.

### 5.10 Settings changes that must feel immediate

- Language: whole UI re-renders instantly, including the tab bar.
- Theme: animated crossfade, no restart.
- Daily goal: Home's today progress updates on return.
- Notifications: permission prompt only when the user enables it.

---

## 6. Ad placement map (free users only)

| Surface | Ads |
|---|---|
| Splash, onboarding | never |
| Question player, any session | never |
| Mock, simulator, exam-day | never |
| Any result or achievement moment | never |
| Home | never (keep it premium-feeling) |
| Practice hub, Finnish dashboard, Stats, Settings | small banner slot allowed |
| Returning to a hub after a completed session | occasional interstitial, rate-limited |

`AdBannerSlot` collapses to zero height when premium or offline. No layout shift.

---

## 7. States every route must handle

Loading, empty, error, offline, free, premium, first launch, returning, no progress, has progress.

Loading uses skeletons, not spinners, for content lists. Errors are a calm sentence plus a retry action, never a red stack trace.
