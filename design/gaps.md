# gaps.md — project status and remaining work

Last reviewed: 2026-09-01 (engine phases 0–7 largely complete).

Handoff log between UI (Claude) and engine (Cursor). **Append** new blockers; do not delete history without reason.

---

## Executive summary

Last updated: 2026-09-01 (bootstrap smokes + 1,500 Q + fixed mocks).

| Layer | Status | Notes |
|---|---|---|
| **Design specs** | Done | `design/*.md` |
| **UI / presentation** | ~95% | All major screens built |
| **Theme + component kit** | Done | `lib/core/theme/`, `lib/core/widgets/` |
| **Localization** | Done | `en` / `fi` / `fr` — native review pending |
| **Demo harness** | Done | `lib/dev/demo_app.dart` (smoke tests) |
| **Test flag (full free)** | Done | `AppFlags.fullFreeForTesting = false` for shipping |
| **Engine / logic** | **~95%** | Sessions, fixed mock decks, Finnish modes, billing, review |
| **Content (JSON)** | **1,500 Q · 1,106 vocab** | `tool/update_vocabulary.py` for vocab only |
| **Notifications (real)** | **~90%** | Local scheduling, l10n, boot receiver |
| **Real app entry** | Wired | `main.dart` → `bootstrap()` |
| **Tests** | **27 passing** | Bootstrap smokes + engine + word help + premium |

**Bottom line:** Real app runs end-to-end. Vocab at 1,106 words. Remaining: device billing QA sign-off (see `design/store_billing_qa.md`).

---

## What works today (real app)

- Six-tab shell with real providers (home, practice, mock, Finnish, stats, settings)
- Full practice loop: daily/quick/topic/mistakes/saved sessions
- **1,500** bundled questions across 7 topics; **3 fixed mock exams** + **30 vocab words**
- Mock exams: fixed decks, timer, grid, exam mode, topic breakdown
- Finnish: flashcards, quiz, spelling, phrases + mastery storage
- Post-session answer review + question report sheet
- Search filter chips (all / weak / unseen / saved / incorrect)
- Real billing via `in_app_purchase` (`fullFreeForTesting = false`)
- Progress reset in settings; weekly summary on stats
- Finnish audio via TTS (`flutter_tts`); autoplay on reveal/listening/spelling
- Phrase categories with drill-down (`/finnish/phrases/:categoryId`)
- Word help chips in practice questions (vocab match + JSON override)
- Paywall purchase phases: purchasing / success / failure
- Custom weekday picker for notification reminders (edit anytime)
- **23 tests** (4 bootstrap smokes + integration)
- Settings persist (language, theme, goals, notifications schedule)
- Local notifications with en/fi/fr copy; Android boot receiver
- Progress export/import via clipboard JSON
- Stats, history, achievements from real progress data
- Support email opens via `url_launcher`
- `flutter analyze` clean

---

## A. UI gaps (small)

| ID | Gap | Priority |
|---|---|---|
| UI-1 | Post-session review list (C5) | Medium |
| UI-2 | Search filter chips (C7) | Medium |
| UI-3 | Vocabulary progress detail (F3) | Low | **Done** |
| UI-4 | Phrase category drill-down (E8) | Low | **Done** |
| UI-6 | Privacy / Terms screens | Medium |
| UI-7 | Paywall purchase phases (H2) | Medium |
| UI-8 | Word help in questions (C1) | Medium |
| UI-10 | **Custom weekday picker** for notifications | **Required for engine** |
| UI-11 | Loading skeletons wired to `UiStatus` | Low | **Done** |

---

# Section 1 — Notifications (full implementation spec)

**Status: NOT DONE.** UI exists; zero backend logic.

### 1.1 Product rules (from `navigation.md` + app design)

- **Local only.** No push server, no login, no FCM/APNs remote payloads.
- **Opt-in.** System permission prompt appears **only when the user turns reminders ON** — never on first launch, never on onboarding.
- **Respect settings.** If reminders off, frequency `off`, or permission denied → cancel all scheduled notifications.
- **Offline-first.** Scheduling uses device clock + `timezone`; no network.
- **Calm copy.** One daily nudge to study — not gamified spam, no streak guilt, no fake urgency.
- **Tap behavior.** Opens app → Home tab. If daily challenge not done today, Home already highlights it; optional deep link to `/home/daily` later.
- **No ads** in notification flows.
- **Premium irrelevant.** Free and premium users get the same reminder feature.

### 1.2 What exists in the codebase today

| Piece | Location | State |
|---|---|---|
| Settings toggle + time row | `settings_screen.dart` | Renders; `onToggleReminders` is no-op in demo |
| Detail screen | `data_screens.dart` → `NotificationSettingsScreen` | Time picker + frequency list; callbacks empty |
| View state | `settings_view_state.dart` | `remindersOn`, `reminderTimeLabel`, `ReminderFrequency` |
| Enum | `ReminderFrequency` | `daily`, `weekdays`, `custom`, `off` |
| l10n keys | `app_{en,fi,fr}.arb` | `settingsNotifications`, `settingsNotificationTime`, `frequency*` |
| **Missing UI** | — | Weekday picker when `custom` is selected (UI-10) |

Demo wiring (`demo_app.dart`):

```dart
onToggleReminders: (_) {},
onTimeChanged: (_) {},
onFrequencyChanged: (_) {},
```

### 1.3 Dependencies to add

```yaml
# pubspec.yaml
dependencies:
  flutter_local_notifications: ^19.0.0   # pin at implementation time
  timezone: ^0.10.0
  flutter_timezone: ^4.0.0             # device IANA timezone for scheduling
```

**Platform setup (required, not optional):**

**Android** (`android/app/src/main/AndroidManifest.xml`):

- `POST_NOTIFICATIONS` permission (API 33+)
- `RECEIVE_BOOT_COMPLETED` — reschedule after reboot
- `SCHEDULE_EXACT_ALARM` / `USE_EXACT_ALARM` — only if using exact alarms; prefer inexact repeating where OS allows
- Boot receiver class from plugin docs (reschedule on device restart)

**iOS** (`ios/Runner/Info.plist`):

- No special key required for local notifications in foreground
- Request authorization at runtime via plugin
- Optional: `UIBackgroundModes` not needed for local scheduled alerts

### 1.4 Files to create (engine owner)

```
lib/core/services/notification_service.dart      # facade: init, schedule, cancel, permission
lib/core/services/notification_scheduler.dart    # maps ReminderFrequency → zoned schedules
lib/domain/settings/notification_settings.dart   # immutable domain model
lib/data/repositories/settings_repository.dart   # read/write Hive (includes notification fields)
lib/features/settings/application/settings_provider.dart
lib/features/settings/presentation/settings_page.dart          # glue: SettingsScreen
lib/features/settings/presentation/notification_settings_page.dart
```

Optional UI addition (Claude or Cursor):

```
lib/features/settings/presentation/screens/weekday_picker_sheet.dart   # Mon–Sun toggles for custom
```

### 1.5 Domain model

```dart
/// Persisted in Hive box `settings`.
class NotificationSettings {
  const NotificationSettings({
    this.enabled = false,
    this.hour = 19,
    this.minute = 0,
    this.frequency = ReminderFrequency.daily,
    this.customWeekdays = const {1, 2, 3, 4, 5}, // ISO: Mon=1 … Sun=7
    this.permissionGranted = false,               // last known OS state
  });

  final bool enabled;
  final int hour;
  final int minute;
  final ReminderFrequency frequency;
  final Set<int> customWeekdays; // only used when frequency == custom
  final bool permissionGranted;

  String get timeLabel =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
}
```

Map to existing `SettingsViewState` in the provider:

- `remindersOn` ← `enabled && permissionGranted`
- `reminderTimeLabel` ← `timeLabel` (preformatted — UI stays locale-agnostic)
- `frequency` ← `frequency`

### 1.6 NotificationService API

```dart
abstract interface class NotificationService {
  /// Call once from main() before runApp.
  Future<void> initialize();

  /// iOS + Android 13+. Call ONLY when user enables reminders.
  Future<bool> requestPermission();

  /// Returns current authorization without prompting.
  Future<bool> checkPermission();

  /// Apply full settings: cancel old, schedule new if enabled + permitted.
  Future<void> applySettings(NotificationSettings settings);

  /// Cancel every pending notification (reminders off / permission denied).
  Future<void> cancelAll();

  /// Called on app launch from notification tap. Returns payload route id.
  String? consumeLaunchPayload();
}
```

**Notification IDs (fixed, never collide):**

| ID | Purpose |
|---|---|
| `1001` | Daily / weekday / custom study reminder |
| `1002` | Reserved: exam countdown (future — e.g. 7 days before target date) |
| `1003` | Reserved: streak-at-risk (future — only if product adds it later) |

Start with **only `1001`** for v1.

### 1.7 Scheduling logic per frequency

All schedules use the user's **local timezone** (`flutter_timezone` + `timezone` package).

| `ReminderFrequency` | Behavior |
|---|---|
| `daily` | One notification every day at `hour:minute` |
| `weekdays` | Mon–Fri at `hour:minute` |
| `custom` | Only on days in `customWeekdays` at `hour:minute` |
| `off` | Cancel all; `enabled` should also be false |

**Implementation approach (recommended):**

1. On every `applySettings`, call `cancelAll()` first.
2. If not enabled or not permitted → stop.
3. For `daily`: use `zonedSchedule` with `matchDateTimeComponents: DateTimeComponents.time` (repeats daily).
4. For `weekdays` / `custom`: schedule **one notification per selected weekday** (IDs `1001`–`1007` sub-ids or separate id range `1101`–`1107`) with `DateTimeComponents.dayOfWeekAndTime`, **or** compute next 14 days of occurrences and schedule individually (simpler to debug; reschedule on app open).

**Reschedule triggers (must all call `applySettings`):**

- User toggles reminders on/off
- User changes time
- User changes frequency or custom days
- App launches (refresh schedules — handles DST changes)
- Device reboot (Android boot receiver → call `applySettings` from stored Hive settings)
- OS revokes permission (detect on resume → set `permissionGranted = false`, cancel all, update UI)

### 1.8 Notification content (localized)

Add keys to `app_{en,fi,fr}.arb`:

```json
"notificationChannelName": "Study reminders",
"notificationChannelDescription": "Reminds you to practise for your citizenship test",
"notificationDailyTitle": "Time to practise",
"notificationDailyBody": "A few questions today keeps you on track.",
"notificationPermissionDeniedTitle": "Notifications are off",
"notificationPermissionDeniedBody": "Enable them in system Settings to get daily reminders."
```

**Android channel:** `study_reminders`, importance `default`, not `max` (calm, not intrusive).

**iOS:** `presentAlert: true`, `presentBadge: false` (v1 — no badge manipulation).

Body variants (v2): rotate 3–5 strings based on day-of-year; v1 uses one string.

### 1.9 UI wiring (step by step)

#### Settings root (`SettingsScreen`)

| User action | Provider method | Side effect |
|---|---|---|
| Toggle reminders ON | `settingsNotifier.enableReminders()` | `requestPermission()` → if granted, `applySettings()` |
| Toggle reminders OFF | `settingsNotifier.disableReminders()` | `cancelAll()`, save `enabled: false` |
| Tap reminder time row | Navigate to `/settings/notifications` | — |

#### Notification settings screen

| User action | Provider method | Side effect |
|---|---|---|
| Toggle ON/OFF | same as above | — |
| Pick time | `settingsNotifier.setReminderTime(TimeOfDay)` | `applySettings()` |
| Pick frequency | `settingsNotifier.setFrequency(ReminderFrequency)` | If `custom`, show weekday sheet; `applySettings()` |
| Pick custom days | `settingsNotifier.setCustomWeekdays(Set<int>)` | `applySettings()` |

#### Permission denied UX

- Toggle snaps back to OFF **or** stays ON but shows inline notice: “Enable notifications in Settings” with button opening `app_settings` (use `app_settings` package or `permission_handler` openAppSettings).
- Never crash, never silent fail.

#### Custom weekday picker (UI-10 — small UI task)

- Show when `frequency == ReminderFrequency.custom`
- Seven toggle rows: Mon … Sun (localized)
- At least one day required; if user deselects all, revert to previous selection
- Can be a sheet below frequency group on `NotificationSettingsScreen`

### 1.10 App launch from notification

```dart
// main.dart or app bootstrap
final payload = notificationService.consumeLaunchPayload();
// payload == 'daily_reminder' → router.go('/home') or '/home/daily'
```

Register tap handler in `NotificationService.initialize()`:

```dart
onDidReceiveNotificationResponse: (response) {
  _pendingPayload = response.payload; // 'daily_reminder'
};
```

### 1.11 Persistence (Hive)

Extend settings box (same box as theme, language, etc.):

```dart
@HiveType(typeId: 12)
class NotificationSettingsAdapter { ... }
```

Fields: `enabled`, `hour`, `minute`, `frequency` (int enum index), `customWeekdays` (List<int>), `permissionGranted`.

On first install: `enabled: false`, `hour: 19`, `minute: 0`, `frequency: daily`.

### 1.12 Testing checklist (notifications)

- [ ] Fresh install: no permission prompt until toggle ON
- [ ] Toggle ON → system dialog → grant → notification fires at set time (use 1-min-ahead test time)
- [ ] Toggle OFF → pending notifications cancelled (verify in OS notification center)
- [ ] Change time → old schedule replaced
- [ ] `weekdays` → no Sat/Sun fire
- [ ] `custom` → only selected days fire
- [ ] Deny permission → UI shows denied state, no crash
- [ ] Kill app, reboot device → reminder still fires (Android boot receiver)
- [ ] Tap notification → app opens to Home
- [ ] Works in `en`, `fi`, `fr` UI locales (notification strings follow **UI language**)
- [ ] Premium and free behave identically

### 1.13 Estimated effort

| Task | Time |
|---|---|
| Packages + platform config | 2–4 hours |
| `NotificationService` + scheduler | 4–6 hours |
| Hive + provider wiring | 2–3 hours |
| Custom weekday UI | 1–2 hours |
| l10n + testing on iOS/Android | 2–3 hours |
| **Total** | **~2 days** |

### 1.14 What notifications do NOT include (v1 scope)

- Push notifications from a server
- Streak-break warnings (reserved ID `1003`)
- Exam countdown alerts (reserved ID `1002` — add in Phase 8)
- Rich images / action buttons
- Notification when daily goal already completed (skip logic — optional v1.1: check before scheduling)

---

# Section 2 — Recommended build order (detailed phases)

Work top to bottom. **Do not skip Phase 0.** Each phase lists: goal, prerequisites, tasks, files, acceptance criteria, and what UI it unlocks.

---

## Phase 0 — Project foundation

**Goal:** Engine can boot, persist one value, and navigate without `DemoApp`.

**Prerequisites:** None.

### Tasks

1. **Dependencies** — add to `pubspec.yaml`:
   - `flutter_riverpod`, `riverpod_annotation` (optional)
   - `go_router`
   - `hive`, `hive_flutter`
   - `path_provider`
   - `intl` (already present)
   - Dev: `hive_generator`, `build_runner` if using typed adapters

2. **Folder scaffold** (per `OWNERS.md`):
   ```
   lib/core/routing/
   lib/core/services/
   lib/core/storage/
   lib/data/models/
   lib/data/repositories/
   lib/data/sources/
   lib/domain/
   lib/features/*/application/
   lib/features/*/presentation/*_page.dart
   ```

3. **`main.dart` bootstrap:**
   ```dart
   void main() async {
     WidgetsFlutterBinding.ensureInitialized();
     await Hive.initFlutter();
     await Hive.openBox('settings');
     runApp(const ProviderScope(child: FinlandAppRoot()));
   }
   ```

4. **`FinlandAppRoot`** — `ConsumerWidget` that watches `themeProvider`, `localeProvider`, builds `MaterialApp.router` with existing `AppTheme`.

5. **Minimal router** — `/` → `DemoShell` temporarily, then replace tab by tab.

### Acceptance criteria

- [ ] App launches without `DemoApp` import in `main.dart` (or feature-flagged)
- [ ] `flutter analyze` clean
- [ ] One Hive write/read round-trip tested

### Unlocks

Everything else.

---

## Phase 1 — Settings persistence

**Goal:** Every settings toggle saves and restores across app restarts.

**Prerequisites:** Phase 0.

### Tasks

1. `SettingsRepository` — CRUD for:
   - `uiLanguageCode`, `questionLanguageCode`
   - `themeMode`
   - `dailyGoal`
   - `bilingualQuestions`, `fastMode`
   - `soundsOn`, `hapticsOn`, `autoplayAudio`
   - `targetDate` (nullable `DateTime`)
   - `onboardingComplete` (bool)
   - **Notification fields** (see Section 1.5) — schema ready even if service comes in Phase 7

2. `settingsProvider` → `SettingsViewState`

3. Glue pages:
   - `SettingsPage` → `SettingsScreen`
   - `NotificationSettingsPage` → `NotificationSettingsScreen`

4. Wire `FinlandApp` to watch `themeProvider` + `localeProvider` — language/theme changes apply instantly.

5. Remove no-op callbacks from demo for settings (or delete `demo_app` settings tab wiring).

### Acceptance criteria

- [ ] Change language → kill app → reopen → language preserved
- [ ] Change theme → persists
- [ ] Change daily goal → persists
- [ ] Notification toggle/time/frequency persist in Hive (scheduling can still be no-op until Phase 7)

### Unlocks

Notifications (Phase 7), onboarding gate, home daily goal display.

---

## Phase 2 — Country config + minimal content pack

**Goal:** Load real JSON from assets; display real questions in the question player.

**Prerequisites:** Phase 0.

### Tasks

1. Create `countries/finland/data/`:
   ```
   app_config.json       # exam name, year, accent, languages, price, free tier limits
   topics.json           # 8–12 topics
   questions.json        # start with 50–100; grow to 1,500+
   ```

2. **Models** (generic names for multi-country future):
   - `CountryConfig`, `Topic`, `Question`, `AnswerOption`

3. `ContentLoader` — load + parse JSON at startup, cache in memory.

4. `tool/validate_content.dart` — CI script: schema, unique IDs, correct answer exists, topic references valid.

5. Register `assets/countries/finland/` in `pubspec.yaml`.

6. `QuestionRepository` — `getByTopic`, `getById`, `search`, `getAll`.

### `app_config.json` shape (starter)

```json
{
  "countryCode": "fi",
  "examNameKey": "examName",
  "examYear": 2027,
  "primaryColor": "#0A4DA2",
  "uiLanguages": ["en", "fi", "fr"],
  "questionLanguages": ["en", "fi"],
  "premium": {
    "productId": "finland_citizenship_lifetime",
    "priceDisplay": "$9.99",
    "freeQuestionLimit": 200,
    "freeMockCount": 1
  }
}
```

### Acceptance criteria

- [ ] `dart run tool/validate_content.dart` passes
- [ ] App loads config without crash
- [ ] Can fetch question by ID from repository in a unit test

### Unlocks

Real sessions, topic lists, search.

---

## Phase 3 — Router + app shell

**Goal:** Replace `Navigator.push` demo wiring with `go_router`; correct back behavior.

**Prerequisites:** Phase 0, Phase 1 (for onboarding gate).

### Tasks

1. Implement route table from `design/navigation.md` (prioritize):
   - `/splash`, `/onboarding`, `/home`, `/practice`, `/mock`, `/finnish`, `/stats`, `/settings`
   - `/practice/topics`, `/practice/session`, `/practice/result`
   - `/settings/notifications`, `/settings/backup`, `/settings/about`, `/settings/sources`
   - `/premium` (modal), `/study-guide`, `/study-guide/:id`

2. `StatefulShellRoute` — six branches, preserve tab stacks.

3. **Shell rules:**
   - Hide bottom bar on: sessions, results, onboarding, splash
   - Result `pop` → hub, not session

4. Onboarding redirect: if `!onboardingComplete` → `/onboarding`.

5. Create `*_page.dart` glue for each tab root (initially still fixture-backed, then providers).

### Acceptance criteria

- [ ] All six tabs work with state preserved
- [ ] Push practice session → tab bar hidden
- [ ] Pop result → lands on practice hub, not question player
- [ ] Deep link `/settings/notifications` works

### Unlocks

Clean navigation for all features; notification tap routing.

---

## Phase 4 — Session engine (core loop)

**Goal:** Real practice — answer questions, see explanations, get a result. Data persists.

**Prerequisites:** Phase 2, Phase 3.

### Tasks

1. **Domain:**
   - `Session`, `SessionAnswer`, `SessionType` (practice, daily, topic, …)
   - `AnswerRecorder` — correct/incorrect, timestamp

2. **Progress storage (Hive):**
   - `question_progress` — per-question: seen, correct count, wrong count, last answered
   - `mistakes` — question IDs with wrong count
   - `bookmarks`, `notes` (questionId → text)

3. **`SessionController` (Riverpod notifier):**
   - `startTopic(topicId)`, `startDaily()`, `startQuick(n)`, `startMistakes()`, `startSaved()`
   - `selectOption(id)`, `next()`, `previous()` (exam only), `exit()`
   - `finish()` → compute result, save history

4. **Question selection algorithms:**
   - Topic: unanswered first, then weak
   - Daily: N questions across topics, biased to weak
   - Mistakes: from mistake bank, oldest wrong first
   - Quick: random 5

5. Glue:
   - `QuestionPage` → `QuestionScreen` with live state
   - `SessionResultPage` → `SessionResultScreen`

6. Wire Home “Start” / “Continue” to real sessions.

### Acceptance criteria

- [ ] Complete 5-question topic session → result shows real score
- [ ] Wrong answer → appears in mistake bank
- [ ] Bookmark + note persist
- [ ] Kill app mid-session → exit confirm on return (or resume — pick one policy)

### Unlocks

Home, practice hub, topic list, mistakes, saved, daily challenge — all functional.

---

## Phase 5 — Progress, stats, and home intelligence

**Goal:** Home and stats reflect real user data.

**Prerequisites:** Phase 4.

### Tasks

1. **Streak** — count consecutive local-calendar days with ≥1 answered question; store `lastStudyDate`, `currentStreak`, `longestStreak`.

2. **Readiness score** — weighted accuracy across topics + mock history; map to `ReadinessBand`; always show disclaimer.

3. **Stats provider** — aggregate from progress boxes: accuracy, topic breakdown, history list.

4. **Home provider** — compose:
   - Today progress vs `dailyGoal`
   - Streak pill
   - Continue session (in-progress or recommended)
   - Weakest topic recommendation
   - Readiness ring

5. Wire `TopicDetailScreen`, `SessionHistoryScreen`, `AchievementsScreen` (achievements can be rule-based stubs first).

6. **Search** — filter `QuestionRepository` + progress flags; add filter chips (UI-2).

### Acceptance criteria

- [ ] After study session, Home today strip updates
- [ ] Stats shows real accuracy
- [ ] History lists completed sessions with date + score
- [ ] Streak increments once per calendar day

### Unlocks

Engagement loop, recommendations, search.

---

## Phase 6 — Mock exams

**Goal:** Timed mock exams with submit confirmation, result, and history.

**Prerequisites:** Phase 4, Phase 5, `mocks.json` in content pack.

### Tasks

1. Load mock definitions from `mocks.json` (question pools or fixed IDs).

2. `MockSessionController` — timer, no reveal until end, grid navigation (optional UI-9).

3. Submit confirmation dialog (already UI-built) → score → `MockResultScreen`.

4. Persist `mock_attempts` — score, duration, per-topic breakdown.

5. Free tier: 1 mock unlocked; rest → paywall (respect `PremiumAccess` + real entitlement later).

6. Exam simulator + exam-day modes — strip chrome per `SessionMode.exam`.

### Acceptance criteria

- [ ] Complete mock → result with time used + topic breakdown
- [ ] Timer counts down; submit on last question works
- [ ] Second mock locked for free user (when `fullFreeForTesting = false`)

### Unlocks

Mock tab, readiness from mock scores, exam-day hub.

---

## Phase 7 — Notifications (implement Section 1)

**Goal:** Real local reminders — full spec in **Section 1** above.

**Prerequisites:** Phase 1 (settings in Hive), Phase 3 (tap → `/home`).

### Tasks

Follow Section 1.3–1.12 exactly:

1. Add packages + platform permissions
2. `NotificationService` + scheduler
3. Wire `SettingsPage` + `NotificationSettingsPage`
4. Build custom weekday picker (UI-10)
5. Boot reschedule + app-resume permission check
6. l10n notification strings
7. Manual test matrix (Section 1.12)

### Acceptance criteria

- [ ] All items in Section 1.12 checked
- [ ] Settings survive reboot; reminders still fire

### Unlocks

Daily engagement without opening the app.

---

## Phase 8 — Finnish / vocabulary module

**Goal:** Real vocab progress, spaced repetition, all Finnish modes.

**Prerequisites:** Phase 2 (`vocabulary.json`), Phase 4 (session patterns).

### Tasks

1. Load `vocabulary.json` + `phrases.json`.

2. `VocabRepository` + `VocabProgress` (per-word mastery, SM-2 or simple buckets matching `MasteryLevel`).

3. Controllers: flashcards, quiz, listening, spelling — same patterns as `DemoFlashcards` but real data.

4. `FinnishDashboardProvider` — real counts, due for review, saved/difficult lists.

5. Finnish session result → updates word mastery.

6. Stats vocabulary section → real data; optional `VocabProgressScreen` (UI-3).

### Acceptance criteria

- [ ] Flashcard “know / don’t know” updates mastery
- [ ] Dashboard counts match stored progress
- [ ] Spelling compares against real word list

### Unlocks

Finnish tab fully functional.

---

## Phase 9 — Premium, billing, and ads

**Goal:** Real freemium; turn off `AppFlags.fullFreeForTesting`.

**Prerequisites:** Phase 2 (`app_config.json` product ID), Phase 6 (mock gating).

### Tasks

1. `PremiumService` — `in_app_purchase`: buy, restore, listen to updates.

2. Persist `isPremium` in Hive; expose via `premiumProvider`.

3. Update `PremiumAccess` to: `isPremium(provider) || AppFlags.fullFreeForTesting`.

4. Wire `PaywallScreen` — purchase phases (UI-7): idle, purchasing, success, failure, restoring.

5. **Ads** (if shipping free tier with ads):
   - Banner SDK behind `AdBannerSlot`
   - Interstitial after session complete — rate-limited, never in sessions/results
   - Collapse when premium or offline

6. Gate content per config: topics, mocks, vocab count, smart practice, simulator.

7. Set `AppFlags.fullFreeForTesting = false` and test full free vs premium paths.

### Acceptance criteria

- [ ] Purchase flow works in sandbox (iOS + Android)
- [ ] Restore purchases works
- [ ] Locked content opens paywall; premium unlocks
- [ ] Ads hidden for premium; visible for free on allowed surfaces only

### Unlocks

Monetization ready for store submission.

---

## Phase 10 — Backup, study guide, and content expansion

**Goal:** Data portability + richer offline content.

**Prerequisites:** Phase 4+ (data to export).

### Tasks

1. **Backup** — export Hive progress to JSON file (`share_plus`); import with confirm + merge/replace policy.

2. **Study guide** — move `GuideFixtures` to `study_guide.json`; loader + provider.

3. **Content scale** — grow questions to 1,500+, vocab to 1,000+; audio asset paths.

4. **Audio service** — play question/vocab audio; TTS fallback (`flutter_tts`).

5. **Report issue** — persist `QuestionReport` locally (already UI-built).

6. **Privacy / Terms** screens (UI-6) — static markdown or WebView from assets.

### Acceptance criteria

- [ ] Export → delete app data → import → progress restored
- [ ] Study guide loads from JSON
- [ ] Audio plays when asset exists; button hidden when not

### Unlocks

Store-ready content and legal pages.

---

## Phase 11 — Polish, QA, and release

**Goal:** Production quality.

**Prerequisites:** All phases above (or conscious deferrals).

### Tasks

1. Run `design/qa-checklist.md` on every screen — light/dark, 200% text, 320pt width.

2. Native l10n review (`fi`, `fr`).

3. Remaining UI gaps: review list (UI-1), word help (UI-8), mock grid (UI-9).

4. Unit tests: scoring, streak, readiness, notification scheduler, content validator.

5. Integration test: onboarding → daily session → result → stats updated.

6. Delete `lib/dev/**` or guard behind `kDebugMode`.

7. App icons, store listings, privacy policy URL.

### Acceptance criteria

- [ ] `flutter test` — comprehensive suite green
- [ ] QA checklist signed off
- [ ] `fullFreeForTesting = false` in release build
- [ ] No PII sent off-device

---

## Phase dependency graph

```
Phase 0 (foundation)
    ├── Phase 1 (settings) ──────────────────────┐
    ├── Phase 2 (content) ──┬── Phase 4 (sessions) ── Phase 5 (stats/home)
    │                         │         │
    └── Phase 3 (router) ─────┘         ├── Phase 6 (mocks)
              │                         ├── Phase 8 (Finnish)
              │                         └── Phase 10 (backup/content)
              │
              └── Phase 7 (notifications) ← needs Phase 1 + 3
                        │
Phase 9 (premium/ads) ← needs Phase 2 + 6
                        │
Phase 11 (polish) ← needs all
```

**Notifications (Phase 7)** can start as soon as **Phase 1 + Phase 3** are done — it does not need the session engine. If you want reminders early for testing, implement Phase 7 right after Phase 3.

**Suggested parallel tracks after Phase 0:**

| Track A (core product) | Track B (engagement) |
|---|---|
| 2 → 4 → 5 → 6 → 8 | 1 → 7 (notifications) |
| 3 runs alongside both | |

---

## C. Contract alignment (brief)

| Contract | Built UI | Engine action |
|---|---|---|
| `UiStatus` | Widgets exist, not wired | Add to all providers |
| l10n keys in state | Resolved strings | Optional migration |
| `LockReason` | `bool locked` | Map in provider |
| `PaywallViewState` phases | `purchasing` bool only | Phase 9 |

---

## D. File ownership

| Owner | Paths |
|---|---|
| Claude (UI) | `lib/core/theme/`, `lib/core/widgets/`, `lib/features/*/presentation/screens/`, `design/` |
| Cursor (engine) | `main.dart`, `app.dart`, `routing/`, `services/`, `storage/`, `data/`, `domain/`, `application/`, `l10n/*.arb`, `countries/`, `tool/`, `test/`, `pubspec.yaml` |

---

## E. Closed (UI complete)

- All major screens, theme, components, l10n scaffold
- Notification **UI** (not logic)
- `AppFlags.fullFreeForTesting`, `PremiumAccess`, nav consistency
- 6 smoke tests

---

## F. Quick reference

```dart
// lib/core/config/app_flags.dart
static const bool fullFreeForTesting = true;  // false before store release
```

Notification entry points:

- `lib/features/settings/presentation/screens/settings_screen.dart`
- `lib/features/settings/presentation/screens/data_screens.dart` → `NotificationSettingsScreen`
- `lib/features/settings/presentation/state/settings_view_state.dart` → `ReminderFrequency`
