# Claude Code task — add 100 practice questions (+ mocks / voice / resources)

Paste this whole file into Claude Code (Opus) in the repo root. Do the work in order. Do not invent a second content pipeline.

---

## 0. Non‑negotiables (read first)

You are working on **Finland Citizenship Test 2027**, an offline Flutter exam‑prep app.

### Current on‑disk truth (verify before editing)

```bash
dart run tool/validate_content.dart
```

Expected baseline today:

| Asset | Count | Path |
|-------|------:|------|
| Questions | **250** (`q_001`…`q_250`) | `assets/countries/finland/data/questions.json` |
| Topics | **11** | `assets/countries/finland/data/topics.json` |
| Mocks | **5** (disjoint decks) | `assets/countries/finland/data/mocks.json` |
| Vocab | 1,106 | `vocabulary.json` |
| Phrases | 115 | `phrases.json` |
| Study articles | 22 | `study_guide.json` |
| Bundled audio MP3s | **0** | `assets/countries/finland/audio/` (empty) |

`design/gaps.md` may still say “1,500 questions”. **Ignore that.** The real pack is **250**. Your job for this task is **+100 questions → 350 total**, then refresh mocks and add a small amount of related resources. Do **not** attempt 1,500 in this session.

### Forbidden tools (will destroy content)

| Never run | Why |
|-----------|-----|
| `python3 tool/build_finland_content.py` | Rewrites questions down to ~126 and overwrites vocab/phrases/guide |
| `dart run tool/assign_mock_questions.dart` | Reassigns mock decks with stride logic; breaks carefully disjoint mocks |
| Deleting or renumbering existing `q_001`…`q_250` | Breaks progress / mock IDs |

### Required source of truth for questions + mocks

```text
tool/build_question_bank.py
```

This script **owns** `questions.json`, `topics.json`, and `mocks.json`.  
Workflow: append new `add(...)` entries in Python → run the script → validate.

---

## 1. How the app uses content (so you don’t break runtime)

### Load path

1. `lib/bootstrap.dart` → `ContentLoader.load()`
2. JSON from `assets/countries/finland/data/`
3. Models in `lib/domain/content/content_models.dart`
4. `ContentRepository` → session / Finnish / guide / home

### Practice sessions

`SessionEngine.buildDeck(...)` pulls question IDs by kind (daily / quick / topic / mistakes / saved / random / smart).

### Mock exams

`SessionEngine.buildMockDeck(mockId)` uses **fixed** `mock.questionIds` in order.  
UI: Mock hub → intro → session with `mockId`. Timer from `minutes`. Exam mode = no per‑question reveal.

### Voice / audio

`lib/core/services/audio_service.dart`:

1. If `audioAsset` exists and the file loads → play MP3  
2. Else → on‑device TTS (`flutter_tts`, Finnish `fi-FI`)

Today: **no MP3s**, Finnish words/phrases/questions with `promptFi` use TTS when sounds are on.  
Question player shows audio if `audioAsset` **or** non‑empty `promptFi`.

### Word help

`WordHelpService` matches vocab terms inside `promptFi`, or uses optional JSON `wordHelp`.  
Exam mode hides word help.

### Study resources

`study_guide.json` articles grouped by `topicId` in `study_guide_provider.dart`.  
Practice hub → Study guide routes.

---

## 2. Question JSON schema (must match exactly)

Each question object:

```json
{
  "id": "q_251",
  "topicId": "society",
  "prompt": "English stem?",
  "promptFi": "Suomenkielinen kysymys?",
  "options": [
    { "id": "a", "text": "...", "correct": false },
    { "id": "b", "text": "...", "correct": true },
    { "id": "c", "text": "...", "correct": false },
    { "id": "d", "text": "...", "correct": false }
  ],
  "explanation": "2–4 adult sentences. Why correct; why others wrong if useful.",
  "sourceTitle": "Constitution of Finland / Election Act / Independent study notes"
}
```

### Authoring API in `build_question_bank.py`

```python
add(
  "society",
  "English prompt?",
  "Suomenkielinen kysymys?",
  [
    ("Correct option", True),
    ("Wrong 1", False),
    ("Wrong 2", False),
    ("Wrong 3", False),
  ],
  "Explanation…",
  "Source title",
)
```

The script assigns sequential IDs and rotates correct option position. Do **not** hand‑edit IDs in the Python list.

### Quality rules (product)

- Independent study tool — **never** claim official citizenship exam questions or government endorsement.
- Facts must be accurate for Finnish institutions (Eduskunta, Kela, Digi‑ ja väestötietovirasto, wellbeing services counties, etc.).
- Adult, calm, precise tone. No emoji. No trick questions that depend on pedantry.
- Exactly **4** options, exactly **1** correct.
- English `prompt` must be **unique** across the whole bank (script checks uniqueness).
- Finnish `promptFi` required for every new question (enables TTS + word help).
- Prefer real public sources in `sourceTitle` (Constitution, Acts, Traficom, Kela, Migri public pages, “Independent study notes” when synthesizing from known curriculum).

---

## 3. Topic IDs (only these)

| ID | Title | Current Q | Add roughly |
|----|-------|----------:|------------:|
| `society` | Society and government | 35 | +12 |
| `everyday` | Everyday life and services | 30 | +12 |
| `history` | History and culture | 30 | +10 |
| `rights` | Rights and responsibilities | 25 | +10 |
| `work` | Working life and taxation | 25 | +10 |
| `geography` | Geography and nature | 25 | +8 |
| `health` | Health and social security | 25 | +8 |
| `traditions` | Traditions and holidays | 15 | +8 |
| `language` | Language and communication | 15 | +8 |
| `safety` | Safety and emergencies | 15 | +8 |
| `education` | Education system | 10 | +6 |
| **Total** | | **250** | **+100 → 350** |

Do not invent new topic IDs in this task.

Suggested theme clusters for the +100 (examples, not a script):

- **society**: EU membership duties, local vs national competence, Åland autonomy basics  
- **everyday**: Digi‑ ja väestötietovirasto, Suomi.fi, libraries, waste sorting, housing company  
- **rights**: Non‑discrimination, children’s rights, freedom of religion, data protection basics  
- **work**: TE services, collective agreements, tax card, occupational safety  
- **health**: Wellbeing services counties, Kela reimbursements, 112 / emergency  
- **safety**: Civil defence, Border Guard vs Police, fire safety  
- **education**: Comprehensive school, early childhood education, YKI / language levels for citizenship context  
- **language**: Official languages, bilingual municipalities, Sámi homeland status  

---

## 4. Mock exams after the +100

Current mocks (disjoint):

| ID | Title | Size | Minutes |
|----|-------|-----:|--------:|
| `mock_1` | Practice Mock 1 · Basics | 20 | 30 |
| `mock_2` | Practice Mock 2 · Everyday & rights | 20 | 30 |
| `mock_3` | Practice Mock 3 · Work & society | 20 | 30 |
| `mock_4` | Practice Mock 4 · Culture & nature | 20 | 30 |
| `mock_final` | Final Full-Length Exam | 40 | 60 |

### Required mock work in this task

1. After questions are 350, **rebuild mocks inside `build_question_bank.py`** (`build_mocks()`).  
   - Keep **disjoint** decks (no shared question IDs between mocks).  
   - Prefer balanced topic mix; final exam should pull from many topics.  
2. Optionally add **one new mock** only if the bank can support it without starving practice:

   | ID | Title | Size | Minutes | Premium |
   |----|-------|-----:|--------:|---------|
   | `mock_5` | Practice Mock 5 · Mixed review | 25 | 35 | `true` if free mocks should stay limited |

   If you add `mock_5`, update `build_mocks()` and ensure validator still passes.  
   Respect `app_config.json` → `premium.freeMockCount` (currently `1`): free users unlock first mock only; rest may be premium‑locked via `premiumLocked: true`.

3. Do **not** use `assign_mock_questions.dart`.

---

## 5. Voice (proper, limited scope for this task)

Full neural MP3 generation is **out of scope** unless a generator script already exists in‑repo (it does not). Do this instead:

### A. Ensure TTS path stays excellent (required)

- Every new question has high‑quality `promptFi` (natural Finnish, not word‑for‑word broken English).  
- Confirm Finnish session + question audio still use `AudioService` / `playFinnishTerm` when `settings.soundsOn`.  
- No Flutter code changes required unless something is broken.

### B. Optional light audio plumbing (only if fast)

If you touch audio:

- Keep `audioAsset` optional on questions / vocab / phrases.  
- Document path convention for future MP3s, e.g.  
  `assets/countries/finland/audio/questions/q_251.mp3`  
- Do **not** invent hundreds of silent placeholder MP3s.  
- Leave `assets/countries/finland/audio/.gitkeep` in place.

### C. Explicitly defer

Bundled neural TTS for all 350 stems → separate future task (`tool/generate_neural_tts.py` + CI). Mention in PR notes as deferred.

---

## 6. More resources (small, high quality)

Do **not** spam low‑value filler. Add only what users can open in Study Guide / Finnish.

### Study guide (+4 to +6 articles)

Edit `assets/countries/finland/data/study_guide.json` (or the builder that owns it if you already use one — currently this file is hand‑maintained / from finland content pipeline; **prefer direct JSON append** for articles so you don’t run `build_finland_content.py`).

Each article:

```json
{
  "id": "society_eu_membership",
  "topicId": "society",
  "title": "Finland in the European Union",
  "summary": "One sentence.",
  "sourceTitle": "Independent study notes",
  "body": [
    "Paragraph 1…",
    "Paragraph 2…"
  ]
}
```

Rules:

- `topicId` must exist.  
- `body` non‑empty.  
- Cover topics that got fewer articles relative to new questions (`education`, `safety`, `language`, `traditions` are good targets).  
- Same independence / disclaimer tone as About copy.

### Phrases (optional +10–20)

Only if time remains: append via `tool/build_phrases.py` **or** careful JSON append with valid `categoryId` from existing phrase categories. Run validator after.

### Vocabulary

**Out of scope** for this task (already 1,106). Do not run `update_vocabulary.py` unless fixing a validator failure you caused.

### Word help

Optional: for 5–10 new questions with hard Finnish terms, add explicit:

```json
"wordHelp": [
  { "id": "wh_1", "term": "eduskunta", "gloss": "Parliament" }
]
```

Not required for all 100.

---

## 7. Execution steps (do in this order)

### Step 1 — Baseline

```bash
git status
dart run tool/validate_content.dart
```

Confirm 250 questions. If not 250, stop and report.

### Step 2 — Author +100 in `tool/build_question_bank.py`

- Append **exactly 100** new `add(...)` calls after the existing ones.  
- Follow the per‑topic distribution table in §3 (±2 per topic is OK if totals still sum to 100).  
- Unique English prompts. Real Finnish. Strong distractors (plausible, not silly).  
- Update any comment headers that say “(35)” etc. so they match new counts (cosmetic).

### Step 3 — Rebuild questions / topics / mocks

```bash
python3 tool/build_question_bank.py
dart run tool/validate_content.dart
```

Expect: **350** questions, 11 topics, mocks consistent, exit 0.

### Step 4 — Study guide resources

Append 4–6 articles to `study_guide.json`. Validate again.

### Step 5 — Flutter sanity

```bash
flutter analyze
flutter test
```

No Dart API changes should be required for questions alone. If you add a 6th mock, confirm Mock hub UI lists it (it should load from JSON automatically).

### Step 6 — Report back

In your final message include:

1. New question count + per‑topic table  
2. Mock list (ids, sizes, whether any new mock / premium flags)  
3. Study articles added (ids)  
4. Voice note: TTS‑only, no new MP3s (or what you did)  
5. Commands you ran and pass/fail  
6. Anything deferred  

---

## 8. Acceptance checklist

- [ ] `questions.json` has **350** questions (`q_001`…`q_350`)  
- [ ] Existing `q_001`…`q_250` content preserved (same stems; IDs stable)  
- [ ] Every new question: `prompt`, `promptFi`, 4 options, 1 correct, `explanation`, `sourceTitle`  
- [ ] No duplicate English prompts  
- [ ] `topics.json` `questionCount` matches actual counts  
- [ ] Mock `questionIds` length = `questionCount`; all IDs exist; decks remain **disjoint**  
- [ ] `dart run tool/validate_content.dart` exits 0  
- [ ] `flutter analyze` clean  
- [ ] `flutter test` green  
- [ ] Study guide has ≥4 new articles with valid `topicId`  
- [ ] Did **not** run `build_finland_content.py` or `assign_mock_questions.dart`  
- [ ] Tone: independent practice material, not official exam claims  

---

## 9. Key files to read before coding

```
tool/build_question_bank.py
tool/validate_content.dart
lib/domain/content/content_models.dart
lib/data/sources/content_loader.dart
lib/domain/session/session_engine.dart
lib/core/services/audio_service.dart
lib/domain/content/word_help_service.dart
lib/features/guide/application/study_guide_provider.dart
assets/countries/finland/data/questions.json   # sample only
assets/countries/finland/data/mocks.json
assets/countries/finland/data/study_guide.json
design/copy.md                                 # tone / disclaimer
```

---

## 10. Out of scope (do not do in this task)

- Growing to 1,000 / 1,500 questions  
- Generating MP3 audio packs  
- Changing billing / `freeQuestionLimit`  
- Redesigning Mock UI  
- Replacing TTS with a new audio engine  
- Running destructive full content rebuilds  

---

**Start now at Step 1.** If validate shows something other than 250 questions, stop and report instead of appending blindly.
