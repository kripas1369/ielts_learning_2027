# qa-checklist.md — visual QA gate

Run this after every Claude Code session. A screen is not done until every box applies.

---

## Per screen

- [ ] Light mode looks intentional (not "default Flutter")
- [ ] Dark mode uses navy surfaces, not gray-on-black; accents still legible
- [ ] Loading state uses skeletons, not a bare spinner
- [ ] Empty state exists and reads like an adult wrote it
- [ ] Error state is one calm sentence plus retry
- [ ] Offline behaves correctly (ad slot collapses to zero height, no layout jump)
- [ ] Free vs premium variants both render
- [ ] No English literals, no raw hex, no magic paddings
- [ ] Every tappable is at least 48×48 with a Semantics label

## Text and language

- [ ] Text scale 200%: no clipping on Home, Question, Paywall, Settings
- [ ] `yhdenvertaisuus` and `kansalaisuushakemus` wrap inside an answer option without ellipsis
- [ ] French accents render fully (no cropped diacritics from tight line height)
- [ ] Finnish and French tab labels fit; they shrink to `caption`, they never disappear
- [ ] Timers and counters use tabular figures and do not jitter

## Layout

- [ ] 320pt-wide phone: nothing overflows
- [ ] 430pt phone: comfortable, not stretched
- [ ] 720pt+ tablet: content max width honored, no stretched cards
- [ ] Safe areas respected top and bottom, including the home indicator
- [ ] Bottom sheets clear the keyboard when a field is focused

## Motion

- [ ] Correct answer: subtle scale + check + success haptic callback
- [ ] Incorrect answer: single shake + icon + text (never color alone)
- [ ] Progress bars tween; they never jump
- [ ] Score counts up once, then rows stagger
- [ ] Streak pulses only when the streak actually incremented
- [ ] Reduce Motion on: everything above becomes instant, no shake, no count-up

## Accessibility

- [ ] VoiceOver/TalkBack reading order is logical
- [ ] Answer options announce letter, text, and state
- [ ] The verdict is announced after reveal
- [ ] Images expose alt text; decorative marks are excluded from semantics
- [ ] Audio controls are labeled in the active language
- [ ] Contrast AA on body text in both themes

## Product integrity

- [ ] No ads on splash, onboarding, any session, any mock, or any result
- [ ] Paywall shows the price once, has a visible "Maybe later", and no scarcity timers
- [ ] Readiness always shows the app-generated disclaimer
- [ ] Nothing implies official exam questions or government endorsement
- [ ] Word help never hints at the correct option, and is absent in exam mode
- [ ] Audio button is absent (not disabled) when audio is unavailable

## Hygiene

- [ ] `flutter analyze` clean
- [ ] `git status` shows no files outside Claude's ownership list
- [ ] `design/gaps.md` updated with every missing state field or l10n key
