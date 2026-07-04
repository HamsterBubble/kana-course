# Progress sync with opaque snapshots

Progress sync saves the existing Progress record JSON to the private Hamster save-progress service and reads that same JSON back into the local Study workspace. The remote service stores one current Progress Snapshot for `kana-course`; it does not understand kana, FSRS cards, or Row gates. The Study workspace remains local-first: practice writes to Hive immediately, then sync attempts run in the background when network access is available.

**Considered options:** full Progress record snapshots (chosen — same format as Hive and Progress transfer, no second schema); per-kana merge (rejected — FSRS card timestamps, due dates, and error logs make "more progress" hard to infer safely); server-side project schema (rejected — couples the generic save service to kana-course internals); manual-only sync (rejected — easy to forget after daily practice).

**Consequences:** Sync conflicts are resolved by the Learner choosing either the local Progress record or the remote Progress Snapshot. The app stores sync metadata locally — the last successful remote `updatedAt` and the last synced payload JSON — outside the Progress record. Network failures never block the core Continue flow. The private progress endpoint and API key are compiled into this personal Study workspace rather than configured as multi-user account settings.
