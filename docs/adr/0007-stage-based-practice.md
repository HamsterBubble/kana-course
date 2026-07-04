# Stage-based practice replaces the lesson flow

The Learner no longer follows a linear Lesson path (Explanation → Drill → Check). Practice is organized as Stage → Row gate → Carrier tier. Stage order is Hiragana → Katakana → Mixed. Within each Stage, gojūon rows unlock sequentially: every kana in a row must reach Mastery (FSRS R ≥ 85%) before the next row opens. Carrier tiers escalate from single-kana Practice items to Words (unlocked row-by-row) to Phrases (unlocked when 80% of the Stage's kana reach Mastery). The Session scheduler assembles each study session; Continue starts a Session instead of queuing Lessons.

**Considered options:** keep Lessons as an optional onboarding path alongside stages (rejected at design review — two progress models); flat pool with no row gates (rejected — loses simple-to-hard pacing); AI-authored Japanese as primary content (rejected — conflicts with bundled audio strategy).

**Consequences:** Lesson domain types, Learning path, Progress gate, Study queue, Explanation/Drill/Check screens, and Lesson assembler are removed. CONTEXT.md terms for the lesson model are retired. New domain types: Stage, Row gate, Carrier tier, Practice item, Session, Session scheduler, Kana heatmap. Content bundle no longer ships Lesson JSON. Progress record schema version bumps with no migration from v2.
