# Japanese Kana Course

A personal workspace for one zero-level Learner to master the Japanese kana — hiragana, katakana, voiced (dakuten/handakuten) and practical yōon combinations — through daily keyboard practice on real vocabulary. Not a multi-user platform — everything serves a single Learner's self-directed study. Delivered as a local Flutter application — see `docs/adr/0001-flutter-local-app.md`.

## Language

**Learner**:
The person using this system to study kana. There is exactly one Learner (the owner).
_Avoid_: User, student, account

**Zero-level**:
The Learner has no prior Japanese knowledge. All content and progression assume starting from scratch.
_Avoid_: Beginner (too vague — could mean N5, could mean "some exposure")

**Kana**:
A single Japanese syllable glyph. The atomic unit of learning in this system. Each kana has a hiragana form, a katakana form, a romaji reading, and belongs to one Sound class. Sokuon (っ/ッ) and Chōonpu (ー) are tracked as kana for mastery purposes.
_Avoid_: Character, letter, syllable (syllable conflates multiple kana)

**Sound class**:
A grouping of kana by phonetic category: Seion (clear), Dakuten (voiced), Handakuten (semi-voiced), Yōon (contracted). See Sound set.
_Avoid_: Kana type, kana family

**Sound set**:
The agreed inventory this system teaches: Seion (46) + Dakuten/Handakuten (25) + practical Yōon (~36, the Duolingo subset — no rare combinations like てぃ/ふゅ). See Scope.
_Avoid_: Full gojūon, all kana combinations

**Scope**:
The Sound set plus Sokuon (っ/ッ) and Chōonpu (ー). No kanji, no grammar, no conversation — kana only.
_Avoid_: Curriculum, syllabus

**Hiragana**:
The cursive kana script used for native words and grammar. One of the two kana scripts the Learner masters.
_Avoid_: Plain kana, soft kana

**Katakana**:
The angular kana script used for loanwords and foreign names. One of the two kana scripts the Learner masters.
_Avoid_: Square kana, hard kana

**Script**:
Hiragana or Katakana — the writing system a kana is rendered in. The same Sound appears in both scripts.
_Avoid_: Alphabet, writing system (too broad)

**Romaji**:
Latin-alphabet romanization of a kana's sound, used as an optional teaching aid. Hidden by default; the Learner may turn it on via Romaji toggle.
_Avoid_: Latin, romanization, phonetic spelling

**Daily study budget**:
On a typical day the Learner spends 30–60 minutes studying. Sessions should fit this window — one clear block, not scattered micro-tasks.
_Avoid_: Study time, learning duration

**Self-contained practice**:
Words, phrases, and audio live inside this system. The Learner does not need external apps to complete the core study loop.
_Avoid_: Integrated learning, all-in-one platform

**Study workspace**:
The Flutter application where the Learner practices kana by typing. Production runs locally on Windows (primary) and optionally Android — never on a public server.
_Avoid_: Website, hosted app

**Dev runtime**:
The developer runs the same Flutter codebase in Chrome via Flutter Web for day-to-day coding and debugging. Not the Learner's production Study workspace — see `docs/adr/0003-flutter-web-dev-runtime.md`.
_Avoid_: Dev environment, debug mode, web app

**Stage**:
One of three script phases the Learner progresses through in order: Hiragana → Katakana → Mixed. Within each Stage the Learner completes Row gates and Carrier tiers before advancing to the next Stage.
_Avoid_: Phase, level, world

**Row gate**:
A gojūon row (or equivalent sound-class row) within a Stage. Every kana in the row must reach Mastery threshold (R ≥ 85%) before the next row unlocks.
_Avoid_: Lesson batch, unit, checkpoint

**Mastery**:
Per-kana recall strength expressed as a percentage — the FSRS retrievability R × 100. The Row gate threshold is 85%.
_Avoid_: Mastered kana, introduced kana, known kana

**Practice item**:
One question in a Session — either a single kana (audio prompt → type kana), a Word (Chinese meaning → type kana), or a Phrase (Chinese meaning → type kana). The Learner always types kana via romaji-to-kana composition on a standard keyboard.
_Avoid_: Drill, exercise, card

**Carrier tier**:
The difficulty layer of Practice items within a Stage: single kana → Word → Phrase. Words unlock row-by-row as Row gates pass; Phrases unlock when 80% of the current Stage's kana reach Mastery threshold.
_Avoid_: Carrier escalation (legacy lesson term)

**Word**:
A real Japanese vocabulary item drawn from an open corpus (Jisho / jmnedict / kaishi), shown in kana form only — no kanji ever rendered. Chinese meaning is the primary prompt. Only Words whose every kana is unlocked by Row gates are eligible.
_Avoid_: Vocabulary entry, term, dictionary item, kanji word

**Phrase**:
A real Japanese short utterance drawn from the corpus, shown in kana only. Unlocks at Carrier tier three within a Stage. Same eligibility rules as Word.
_Avoid_: Example sentence, example

**Session**:
The ordered list of Practice items the Continue action delivers. Built by the Session scheduler: due Scheduled review first, then Weak kana, then new kana and Carrier items.
_Avoid_: Study queue, daily plan, lesson

**Scheduled review**:
FSRS-driven resurfacing of kana the Learner is at risk of forgetting. Tracked per kana with stability, difficulty, and due date. See ADR-0008.
_Avoid_: Leitner box, SRS (as product term)

**Weak kana**:
A kana with R < 70% or at least three wrong recalls in the past seven days. The Session scheduler overweight these in practice.
_Avoid_: Leech, problem card

**Stubborn kana**:
A kana with at least five wrong recalls in the past seven days. Receives extra practice weight; eligible for AI practice composition when enabled.
_Avoid_: Leech card

**Session scheduler**:
Pure function that assembles a Session from Progress record, Corpus, and current Stage/Row gate state. Priority: due review → Weak kana → new kana → Carrier items.
_Avoid_: Study queue assembler

**Continue**:
The primary action when opening the Study workspace. One tap starts a Session assembled by the Session scheduler.
_Avoid_: Start, resume

**AI practice**:
An optional, user-initiated mini-Session composed from Corpus entries matching the Learner's focus (weak kana, a Row gate, or a free-text filter). AI selects and orders existing Corpus items — it never authors new Japanese text. Requires network and a configured API key. See ADR-0009.
_Avoid_: AI lesson, generated content

**Kana heatmap**:
The fifty-kana chart on the home screen. Each cell is colored by Mastery percentage (FSRS R).
_Avoid_: Progress map (legacy introduced/mastered colors)

**Per-kana error log**:
Wrong kana ids recorded on every incorrect answer, with timestamps. Used for Weak kana and Stubborn kana detection and for FSRS Again ratings.
_Avoid_: Missed item (legacy Check term)

**Word alignment**:
When a Word or Phrase answer is wrong, the system compares the submitted kana to the expected kana character-by-character, marks wrong positions in red, and records errors only for the mis-typed kana ids. The Learner must re-type the full answer until correct before advancing.
_Avoid_: Partial credit

**UI language**:
All app chrome — buttons, labels, settings, error messages — is written in Chinese.
_Avoid_: Localization, i18n

**Progress record**:
All persisted state about the Learner — per-kana FSRS cards, per-kana error log, current Stage, schema version. Stored in a local database on the Learner's device. No migration from the legacy lesson-based schema — a version mismatch resets progress.
_Avoid_: User data, save file, progress data, localStorage

**Progress sync**:
Keeping the local Progress record and the remote Project Progress Slot's current Progress Snapshot aligned when network access and credentials are available.
_Avoid_: Cloud save, user sync, account sync

**Sync conflict**:
The local Progress record and the remote Progress Snapshot have both changed since the last successful Progress sync.
_Avoid_: Sync error, merge conflict, version mismatch

**Progress transfer**:
Manually exporting the Progress record to a portable file and importing it via the OS file picker as a fallback path.
_Avoid_: Backup, sync, cloud save

**Romaji toggle**:
A Learner-controlled setting to show or hide romanization alongside Japanese text. Default off.
_Avoid_: Furigana, phonetic hint, reading aid

**Corpus**:
The bundled, build-time-frozen dataset of Words and Phrases (kana form, romaji, Chinese meaning, source, JLPT tag) from which Practice items are drawn at runtime. Shipped as a read-only Content bundle; never fetched live.
_Avoid_: Word bank, dictionary, dataset, scraped data

**Content bundle**:
The Corpus and kana audio metadata, shipped as structured data bundled in the app (JSON under assets). Separate from the Progress record — content is read-only at runtime.
_Avoid_: Course data, lesson files, CMS

**Kana audio**:
Pre-generated audio files bundled as Flutter assets, produced at build time via VOICEVOX on the developer machine. One file per kana (`kana-{id}.mp3`). Played at runtime — no live synthesis on the Learner's device.
_Avoid_: TTS, speech synthesis, streaming audio

**Word audio**:
Pre-generated audio for Corpus Words, bundled the same way as Kana audio. Word Practice items play Word audio when available; until Word audio is bundled, Word items use Chinese meaning only as the prompt.
_Avoid_: TTS

**Voice pack**:
The complete set of bundled audio files for one VOICEVOX speaker and style. Voice selection switches which voice pack is played. See `docs/adr/0002-voice-pack-assets.md`.
_Avoid_: Voice profile, speaker preset, audio set

**Voice selection**:
A Learner-controlled setting to choose which voice pack reads audio. Default is 四国めたん ノーマル.
_Avoid_: Speaker picker, voice setting, narrator

**Progress display**:
Shows current Stage, Row gate progress, due Scheduled review count, Weak kana count, and the Kana heatmap. No streaks, XP, badges, or other gamification.
_Avoid_: Dashboard, stats, achievements

**Local-only deployment**:
The Flutter app runs entirely on the Learner's device — never deployed to a public server. Content bundle, voice packs, and Progress record all live locally. Core practice is fully offline; AI practice is the only optional network feature.
_Avoid_: Self-hosted, on-premise, localhost

**Kanji deferral**:
Kanji is not taught in this system at all. Words shown are always rendered in kana; any kanji in the source Corpus entry is stripped at build time.
_Avoid_: Delayed kanji, no kanji phase, kanji hidden

## Out of scope (removed from prior model)

The following concepts are no longer part of this product and must not be reintroduced without a new design conversation:

- Lesson, Explanation, Drill, Check, Lesson structure, Learning path, Progress gate
- Introduced kana, Mastered kana (binary lifecycle) — replaced by per-kana Mastery (FSRS R)
- Review Lesson, Study queue (legacy shapes)
- Conversation ability, Content comprehension, Foundation phase
- Grammar Lessons, Pronunciation drills
- Incidental kanji (there is no kanji at all)
- Leitner-box Scheduled review — replaced by FSRS (ADR-0008)
