# Japanese Kana Course

A personal workspace for one zero-level Learner to master the Japanese kana — hiragana, katakana, voiced (dakuten/handakuten) and practical yōon combinations — through a Duolingo-style incremental path. Not a multi-user platform — everything serves a single Learner's self-directed study. Delivered as a local Flutter application — see `docs/adr/0001-flutter-local-app.md`.

## Language

**Learner**:
The person using this system to study kana. There is exactly one Learner (the owner).
_Avoid_: User, student, account

**Zero-level**:
The Learner has no prior Japanese knowledge. All content and progression assume starting from scratch.
_Avoid_: Beginner (too vague — could mean N5, could mean "some exposure")

**Kana**:
A single Japanese syllable glyph. The atomic unit of learning in this system. Each kana has a hiragana form, a katakana form, a romaji reading, and belongs to one Sound class.
_Avoid_: Character, letter, syllable (syllable conflates multiple kana)

**Sound class**:
A grouping of kana by phonetic category: Seion (clear), Dakuten (voiced), Handakuten (semi-voiced), Yōon (contracted). See Sound set.
_Avoid_: Kana type, kana family

**Sound set**:
The agreed inventory this system teaches: Seion (46) + Dakuten/Handakuten (25) + practical Yōon (~36, the Duolingo subset — no rare combinations like てぃ/ふゅ). See Scope.
_Avoid_: Full gojūon, all kana combinations

**Scope**:
The Sound set plus Sokuon (っ/ッ) and Chōonpu (ー). The full coverage of the course. No kanji, no grammar, no conversation — kana only.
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
Latin-alphabet romanization of a kana's sound, used as a teaching aid and answer key. Always shown with Romaji toggle on; hidden when the Learner turns it off.
_Avoid_: Latin, romanization, phonetic spelling

**Daily study budget**:
On a typical day the Learner spends 30–60 minutes studying. Sessions should fit this window — one clear block, not scattered micro-tasks.
_Avoid_: Study time, learning duration

**Self-contained curriculum**:
Lessons, words, sentences, and audio live inside this system. The Learner does not need external apps to complete the core study loop.
_Avoid_: Integrated learning, all-in-one platform

**Lesson**:
One unit of study the Learner works through — introduces a small batch of new Kana (4–7), drills them, and checks understanding. A typical session covers one Lesson or a Lesson plus review.
_Avoid_: Module, unit, chapter

**Study workspace**:
The Flutter application where the Learner opens Lessons and completes exercises. Production runs locally on Windows (primary) and optionally Android — never on a public server.
_Avoid_: Website, hosted app

**Dev runtime**:
The developer runs the same Flutter codebase in Chrome via Flutter Web for day-to-day coding and debugging. Not the Learner's production Study workspace — see `docs/adr/0003-flutter-web-dev-runtime.md`.
_Avoid_: Dev environment, debug mode, web app

**Explanation**:
The part of a Lesson that introduces new Kana — each glyph with its romaji, audio, and a few Word examples the Learner reads and listens to.
_Avoid_: Lecture, tutorial, content block

**Drill**:
Interactive practice within a Lesson — recognition, listening discrimination, typing, fill-in-the-blank — before the Learner is tested.
_Avoid_: Exercise, practice, activity

**Check**:
A short assessment at the end of a Lesson that verifies the Learner understood the new Kana. Failure means the Lesson is not complete.
_Avoid_: Quiz, test, exam

**Lesson structure**:
Every Lesson follows Explanation → Drill → Check. No Lesson skips a stage.
_Avoid_: Lesson flow, lesson format

**Lesson batch**:
The 4–7 new Kana a Lesson introduces. Not strictly one row — batches may cut across rows to balance difficulty and example availability (Duolingo pace).
_Avoid_: Lesson group, kana set

**Introduced kana**:
A Kana becomes Introduced the moment its Explanation has been shown to the Learner. Only Introduced kana may appear in Word and Sentence examples from that point on.
_Avoid_: Seen kana, presented kana, learned kana (too strong)

**Mastered kana**:
A Kana becomes Mastered when the Lesson that introduces it passes its Check. Mastered kana enter Scheduled review. The Lesson's Kana move from Introduced → Mastered as a batch on Check passage.
_Avoid_: Known kana, passed kana, learned kana (ambiguous with Introduced)

**Word**:
A real Japanese vocabulary item drawn from an open corpus (Jisho / jmnedict / kaishi), shown in kana form only — no kanji ever rendered. The carrier for early-lesson Kana practice. Only Words whose every kana is Introduced are eligible to appear.
_Avoid_: Vocabulary entry, term, dictionary item, kanji word

**Sentence**:
A real Japanese short utterance drawn from the corpus, shown in kana only. The carrier for later-lesson Kana practice once enough kana are Introduced to compose meaningful sentences. Only Sentences whose every kana is Introduced are eligible.
_Avoid_: Example sentence, phrase (too loose), example

**Carrier**:
Either a Word or a Sentence — the kana-bearing material used in Drill, Check, and review items. The system escalates from Word carriers to Sentence carriers as the Learner progresses.
_Avoid_: Example, exercise content

**Carrier escalation**:
The rule that early Lessons use Word carriers (because few kana are Introduced) and later Lessons add Sentence carriers (once enough kana permit). Carriers are always real corpus items, never synthetic.
_Avoid_: Difficulty progression, content ramp

**Scheduled review**:
The system automatically resurfaces kana the Learner is at risk of forgetting, based on recall performance. Runs daily alongside new Lessons. Tracked per-Kana, not per-Lesson.
_Avoid_: SRS, spaced repetition, flashcards

**Review Lesson**:
A Lesson whose sole job is consolidating kana from several prior Lessons. Introduces no new kana.
_Avoid_: Review module, recap session

**Learning path**:
The ordered sequence of all Lessons covering the Scope. The Learner progresses strictly linearly — no skipping ahead.
_Avoid_: Curriculum, course outline, syllabus

**Progress gate**:
A Lesson that stays locked until the Learner passes the preceding Lesson's Check.
_Avoid_: Prerequisite, unlock condition

**Explanation language**:
All Explanations are written in Chinese. Japanese appears in Carriers, Drills, and Checks — not in teaching prose.
_Avoid_: Instruction locale

**UI language**:
All app chrome — buttons, labels, settings, error messages — is written in Chinese.
_Avoid_: Localization, i18n

**Progress record**:
All persisted state about the Learner — Introduced kana set, Mastered kana set, Scheduled review queues, completed Lessons, current position on the Learning path. Stored in a local database on the Learner's device.
_Avoid_: User data, save file, progress data, localStorage

**Progress transfer**:
Exporting the Progress record to a portable file and importing it on another device via the OS file picker. The only cross-device sync mechanism.
_Avoid_: Backup, sync, cloud save

**Romaji toggle**:
A Learner-controlled setting to show or hide romanization alongside Japanese text. Default on during early Lessons; the Learner turns it off when ready.
_Avoid_: Furigana, phonetic hint, reading aid

**Check passage**:
Clearing a Lesson's Check — requires at least 80% correct AND retrying every Missed item until correct. Only then does the Lesson's Kana become Mastered and the Progress gate open.
_Avoid_: Passing grade, lesson completion, quiz pass

**Missed item**:
An answer the Learner got wrong during a Check. Must be retried until correct before Check passage is granted.
_Avoid_: Wrong answer, incorrect response

**Continue**:
The primary action when opening the Study workspace. One tap starts the Learner's session — the system queues Scheduled review first, then the next Lesson on the Learning path.
_Avoid_: Start, resume, dashboard CTA

**Study queue**:
The ordered list of work the Continue action delivers — Scheduled review items, then the next unlocked Lesson, then any due Review Lesson.
_Avoid_: Daily plan, todo list, session agenda

**Corpus**:
The bundled, build-time-frozen dataset of Words and Sentences (kana form, romaji, source, JLPT tag) from which Carriers are drawn at runtime. Shipped as a read-only Content bundle; never fetched live.
_Avoid_: Word bank, dictionary, dataset, scraped data

**Content bundle**:
Lesson definitions and the Corpus, shipped as structured data bundled in the app (JSON under assets). Separate from the Progress record — content is read-only at runtime.
_Avoid_: Course data, lesson files, CMS

**Lesson audio**:
Pre-generated audio files bundled as Flutter assets, produced at build time via VOICEVOX on the developer machine. Played at runtime — no live synthesis on the Learner's device.
_Avoid_: TTS, speech synthesis, streaming audio

**Voice pack**:
The complete set of Lesson audio files for one VOICEVOX speaker and style. Voice selection switches which voice pack is played. See `docs/adr/0002-voice-pack-assets.md`.
_Avoid_: Voice profile, speaker preset, audio set

**Voice selection**:
A Learner-controlled setting to choose which voice pack reads Lesson audio. Default is 四国めたん ノーマル; the Learner may switch to any voice pack bundled in the app.
_Avoid_: Speaker picker, voice setting, narrator

**Progress display**:
Shows current position on the Learning path, Introduced/Mastered kana counts, and Scheduled review completion only. No streaks, XP, badges, or other gamification.
_Avoid_: Dashboard, stats, achievements

**Local-only deployment**:
The Flutter app runs entirely on the Learner's device — never deployed to a public server. Content bundle, voice packs, and Progress record all live locally. Fully offline-capable.
_Avoid_: Self-hosted, on-premise, localhost

**Kanji deferral**:
Kanji is not taught in this system at all. The system is a kana-only workspace. Words shown are always rendered in kana; any kanji in the source Corpus entry is stripped at build time.
_Avoid_: Delayed kanji, no kanji phase, kanji hidden

## Out of scope (removed from prior model)

The following concepts from the prior "general Japanese" model are no longer part of this product and must not be reintroduced without a new design conversation:

- Conversation ability, Content comprehension, Foundation phase
- Grammar Lessons, Pronunciation drills
- Incidental kanji (there is no kanji at all)
- Hiragana milestone as a "phase" (the whole course is the kana milestone)
