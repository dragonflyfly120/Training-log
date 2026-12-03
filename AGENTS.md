# Development notes
- Keep mobile-first Traditional Chinese UI. User wants iterative development; avoid unnecessary features.
- Core hierarchy gym → body part → exercise; independent stable exercise IDs by gym; remember current choices. Initial library from user (34 names per gym).
- Date only, no start/end times or duration. Default working set and kg; all initial base/load values zero, total automatically calculated. Support side vs total, with other unit displayed.
- Separate editable exercise defaults from historical set snapshots. Preserve data across updates; add version migration when schema changes. Never silently reset existing user data during a migration.
- Summary must show all actual weights, counts by weight, and individual sets, preserving supersets and drop stages. No invented reps or weights. Keep TXT export and JSON backup.
- Current implementation static index.html, manifest, service worker. Test with browser after edits; bump service worker cache version as needed.
- Default summary compact: exercise, actual weight, repetitions per set. Expand for breakdown; support concise and full TXT exports. No time fields.

- V0.2: home/setup/work/edit/summary/history/settings views; date and gym are fixed per session; history calendar + list; group records by stable exercise ID, newest block/set first. Separate edit buffer from new-set draft; summary supports direct edit of historical sets. Preserve v1 storage key and schema.
