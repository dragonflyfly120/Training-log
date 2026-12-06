# Development notes

## Product
- Mobile-first PWA with a Traditional Chinese UI. The user develops iteratively: build what is asked and avoid features nobody requested.
- Core hierarchy: gym → body part → exercise. Exercise IDs are stable and per gym. Remember the user's current choices.
- Training page: one page with preview and edit modes.
  - Edit-mode toolbar: undo, redo, save, cancel, delete.
  - Save is disabled until something changes.
  - A red dot appears only after the user tries to leave with unsaved changes.
- Every editable screen has back / undo / redo / save / cancel icons. Undo history resets when the user leaves the screen.
- A week is always Sunday to Saturday. Use `weekStart()` for every week calculation.
- Gym colours appear on training pages. Light, dark and auto themes are all supported; light CSS is derived from the dark CSS by `buildLightCss`.

## Data
- Data lives in localStorage key `training-log.v1`. Keep that key and stay compatible with the existing schema.
- Never silently reset user data. When the data shape changes, add a migration.
- Do not commit personal training data or exported JSON backups.
- Optional timing fields:
  - Session: `startedAt`, `endedAt`, `durationMs`, `timed:false`.
  - Set: `at`.
  - Missing timing data shows as 「無紀錄」.
- Historical sets are snapshots. Editing an exercise's defaults must not rewrite history.
- The summary shows the actual weights and reps, and keeps supersets and drop stages intact. Never invent reps or weights.
- Keep the TXT export, the image export and the JSON backup working.

## Implementation
- Static files only: index.html (inline CSS and JS), manifest.webmanifest, sw.js, icons/.
- Every release:
  - Bump the version string in `home()` in index.html.
  - Bump `CACHE` in sw.js.
  - Test in a headless browser at 390×844, in both dark and light themes.
- Backlog: see TODO.md.
