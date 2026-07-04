# Optional AI practice as corpus composition

AI practice is a user-initiated, optional feature — not part of the offline core loop. When enabled, the Learner provides an API key (stored locally) and requests a mini-Session focused on weak kana, a Row gate, or a free-text filter. The AI composes Practice items by selecting and ordering existing Corpus entries; it never authors new Japanese strings. Generated sessions are validated against unlocked kana ids, persisted locally, and enrolled in FSRS like algorithmic sessions. Stubborn kana (≥ 5 wrong recalls in 7 days) are a suggested focus but not auto-triggered.

**Considered options:** AI generates novel Japanese sentences (rejected — no bundled Word audio, hard to validate); AI plans every daily Session (rejected — breaks offline-first); no AI at all (rejected — Learner wants optional targeted practice).

**Consequences:** P1 ships without AI implementation (interface stub only if needed). P3 adds `AiPracticeComposer` behind a settings toggle defaulting off. Network is required only for AI practice; core Continue flow remains offline. AI-generated sessions must pass the same Word alignment and per-kana FSRS update path as algorithmic items.
