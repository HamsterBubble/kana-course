# Kana-only product pivot

The product is redefined as a kana-learning workspace. The prior model (Foundation phase → conversation ability → content comprehension, with grammar Lessons, pronunciation drills, deferred kanji) is removed. The new Scope is the Sound set: Seion (46) + Dakuten/Handakuten (25) + practical Yōon (~36, Duolingo subset) + Sokuon (っ/ッ) + Chōonpu (ー), taught in both hiragana and katakana. No grammar, no conversation, no kanji ever appears.

**Considered options:** keep the broader Japanese goal and merely deepen the kana phase (rejected — the Learner wants focus, and a half-built grammar layer competes for attention); defer grammar to "v2" without removing the model (rejected — ambiguous scope leads to mixed-model code).

**Consequences:** CONTEXT.md is rewritten; terms like Conversation ability, Foundation phase, Pronunciation drill, Incidental kanji, Hiragana milestone are removed. Legacy Lesson JSON, domain layer, content layer, and most UI are demolished and rebuilt per the new model (see ADR-0006 for legacy strategy, if added). Audio coverage extends to every kana, every Corpus Word, and every Corpus Sentence — voice pack size grows from tens of files to thousands.
