# Parity findings, 10 Dec 2026

Test: `scripts/export-parity-fixtures.ts` writes `godot/data/parity_fixtures.json` from the TypeScript rules (1642 cases);
`godot/tests/parity.tscn` runs the GDScript copies against it. Result: 4275 checks passed, 3 FAIL (all save migration).
Covered with no mismatch: shot rating, streaks, messages, points (all zooms); role bonuses for all roles x all animals;
mask_name; clear_time_of_day; game animal list; count-round choices; random-round properties (mini games);
about 45 save inputs including old-schema, junk, duplicate and out-of-range cases.

Note: during this session the TS `filterKnown` was changed to remove duplicates and Godot `migrate` gained type-safe
checks (other agents). The dedup difference seen earlier no longer shows. Findings below are against the working tree
at the time of the run [VERIFY after those changes are committed].

## 1. Truthy values for flags (quest flags, rareOwlSpotted, whisperGroveDiscovered, wildCamperUnlocked, ...)
- Input: `{"questProgress":{"lostPuppy":{"started":1,"foundPawprints":"yes","completed":true}}}` and
  `{"rareOwlSpotted":1,"whisperGroveDiscovered":"x","wildCamperUnlocked":1}`.
- TS (`Boolean(x)`): started true, foundPawprints true; rareOwlSpotted, whisperGroveDiscovered, wildCamperUnlocked true.
- Godot (`_bool`, strict): all false except real `true`.
- Which looks right: Godot is stricter and safer for junk; real saves only ever hold booleans, so impact is nil in practice.
  Either side can be changed to match; deciding which is a call for John/Indie [VERIFY]. Proposed fix: make TS use
  `value === true` (matches the new Godot helper). Not applied.

## 2. Huge photograph counts
- Input: `photographCounts` with a value of 1e9.
- TS keeps 1000000000; Godot caps at 1000000.
- Which looks right: Godot cap seems a deliberate guard; TS has no cap. Proposed fix: add the same cap to TS
  `migratePhotographCounts`, or drop it from Godot. Not applied [VERIFY intent].

## Notes
- Fixtures are regenerated with `npx -y vite-node scripts/export-parity-fixtures.ts` (deterministic; re-run after any TS rule change).
- `test-godot.sh` prints the FAIL lines and the count but only fails the suite on SCRIPT ERROR, so it stays green during triage.
- Random mini-game rounds (Godot uses unseeded randomness) are checked by properties, not exact output.
