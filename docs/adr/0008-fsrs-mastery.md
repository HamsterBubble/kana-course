# FSRS as the per-kana mastery model

Per-kana progress is expressed as Mastery percentage — the FSRS retrievability R × 100 — replacing the legacy Introduced/Mastered binary lifecycle and Leitner-box Scheduled review. Target desired retention is 0.85 (aligned with Row gate threshold). Wrong answers apply an Again rating, immediately lowering R and shortening the review interval; correct answers advance the FSRS card. The `fsrs` Dart package implements scheduling.

**Considered options:** keep Leitner and map box level to a display percentage (rejected — poor fit for "current recall probability"); historical correct-rate percentage (rejected — monotonic, gameable); full FSRS with per-learner parameter optimization (deferred — use package defaults until enough review history exists).

**Consequences:** `KanaProgress`, `KanaReviewItem`, and `KanaReviewScheduler` are removed. Progress record stores per-kana FSRS card state plus a timestamped error log for Weak/Stubborn kana detection. UI heatmap colors cells by R%. Row gate and Phrase unlock predicates read R% directly. ADR-0004's Introduced/Mastered lifecycle is superseded for scheduling purposes; eligibility for Word carriers is derived from unlocked Row gates instead of an Introduced set.
