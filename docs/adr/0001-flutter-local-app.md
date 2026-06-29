# Flutter local app instead of web

The Study workspace is a Flutter application that runs locally on the Learner's machine (Windows first, Android optional). It is never deployed to a public server. We chose Flutter over a browser-based app because the Learner wants offline study, bundled Lesson audio as assets, a native desktop experience for 30–60 minute sessions, and optional mobile review — all from one codebase.

**Considered options:** local web app (static files + localStorage); Electron wrapper; Flutter.

**Consequences:** Progress lives in a local database (Hive), not browser storage. Lesson audio must be pre-generated and bundled — VOICEVOX runs only at build time on the developer machine, never at runtime on the Learner's device. Voice selection switches between pre-built voice packs, not live synthesis.

For day-to-day development we run the same Flutter app in Chrome (ADR-0003); that does not change the production Study workspace targets above.
