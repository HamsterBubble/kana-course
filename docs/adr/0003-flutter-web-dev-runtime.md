# Flutter Web for development only

During active development, the app is run and debugged via Flutter Web (`flutter run -d chrome`) for fast hot reload and easy DevTools access. This is a **developer workflow** choice, not a change to where the Learner uses the Study workspace in production.

**Production platforms remain:** Windows desktop (primary), Android (optional). The Learner's local-only, offline Study workspace is not a hosted website.

**Considered options:** Windows desktop for daily dev (slower iteration); dual-target from day one.

**Consequences:** Code must stay cross-platform — no web-only shortcuts in domain logic. Platform-specific behavior (file paths, optional Pronunciation drill recording) uses Flutter platform checks and is verified on Windows before release slices close. Hive, just_audio, and file_picker all support web for dev smoke tests.
