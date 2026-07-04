# Per-kana progress tracking, not per-lesson

> **Superseded** for mastery scheduling by ADR-0008 (FSRS). Row-gate eligibility replaces the Introduced set for Carrier selection; see ADR-0007.

The Progress record tracks Introduced and Mastered sets of individual Kana, not completed Lessons. A Lesson is the Learner's experience unit, but the unit of progress is the Kana: when a Lesson's Check passes, its batch of Kana moves from Introduced to Mastered as a group, and each enters Scheduled review independently. The Study queue, Carrier eligibility (which Words and Sentences may appear), and the Progress gate all key off Kana state, never off "completed lesson ids."

**Considered options:** keep per-lesson tracking with kana as side data (rejected — the system cannot answer "which kana can I use in this sentence" cleanly without per-kana state); hybrid with both layers (rejected — two sources of truth, sync bugs); per-kana only with no lesson concept (rejected — Learner experience needs the Lesson shape for pacing).

**Consequences:** The domain model has Kana as a first-class entity with a lifecycle (not introduced → introduced → mastered). Progress record schema stores two sets of kana ids plus per-kana Scheduled review state. The legacy `completedLessonIds` set is removed; lesson completion is derivable as "all Kana in this Lesson's batch are Mastered." Carrier eligibility for Drill/Check generation is a pure function of the Introduced set.
