# Wildlife Explorer — Task Board

> Written for agentic assistants (Claude Code, GitHub Copilot). Read `AI.md` first, then `AGENTS.md`.
> Each task ends with a **Done when** check.
>
> **Rules for this file** (see `AGENTS.md`):
> 1. Holds only **open / planned** work. When a task is DONE, **move it into `CHANGELOG.md`**.
> 2. Solo project today — no single-writer concern yet.
> 3. Commit straight to `main` — no branch-per-task.
>
> Tasks below are reformatted from `CURRENT_CODE_REVIEW.md`'s "Next detailed review priorities" — not
> newly invented. `CURRENT_CODE_REVIEW.md` itself is left as-is (it's this repo's existing milestone
> baseline record, a different purpose than an open-work tracker).

---

> **Format note (2026-07-28):** split from a single `docs/TASK_BOARD.md` into `TASK_BOARD_NOW.md`/`_SOON.md`/`_NEXT.md`/`_SOMEDAY.md` by the existing four bands — see `decisions/2026/D-2026-07-28-wildlife-explorer-task-board-split.md`. Same rules apply to all four files.

---

# 🔴 NOW — Milestone 5 review priorities

All five 2026-07-20 review priorities are graduated to `CHANGELOG.md` as of 2026-07-21's sweep.
"Photo Mode: animals wander in and out of frame" graduated to `CHANGELOG.md` same-day (2026-07-28) — see
`DECISIONS.md`'s `D-2026-07-28-photo-mode-wandering-animals`. "Blur reflects photo timing, with
per-animal difficulty" graduated same-day too — see `D-2026-07-28-timed-blur-and-photo-difficulty`.
"Class/role skills" graduated same-day too — see `D-2026-07-28-explorer-role-bonuses`. A real follow-up
was logged from that work: `docs/copilot-packages/05-bonus-photo-variants.md`'s Track B (wiring the
Wildlife Photographer's bonus 6th photo in for real once its art lands) is not yet a task-board entry —
add one when that art is generated.
"Day/night mood in the Camera panel" graduated to `CHANGELOG.md` 2026-10-28.

---

## Write the privacy/data-handling statement — TODO
**Decided 7 Dec 2026 (D-2026-12-07-decision-briefs-round-1):** write it now. All game state is believed to be browser storage only; confirm there
are no network calls before saying so. Audience: ages 8 to 14 and families.
**Effort:** low · **Risk:** low — words only, but they must be true.

```text
1. Check the web and Godot code for any network call, analytics or cloud save.
2. Write a short plain statement that no data leaves the device.
3. Ask John (and Indie) where it goes: in the game, the README, or the Pages site.
```

**Progress (unstick sweep, 9 Dec 2026):** steps 1 and 2 done; step 3 is on John's waiting list.
Code check: `src/` and `index.html` make no network calls (no `fetch`, XHR, WebSocket, beacon, analytics or
outside fonts or scripts); the only storage is `localStorage` (save in `src/state/saveGame.ts`, mute choice in
`src/audio/sound.ts`). Godot saves to `user://` (`godot/autoload/save.gd`, `sfx.gd`), has no HTTP code, and
its Android preset has `permissions/internet=false`. Draft (Indie can change it):

> **Your game stays on your device.** Wildlife Explorer saves your progress, and whether the sound is on,
> only on the phone, tablet or computer you play on. There are no accounts, no ads and no chat, and the game
> never sends your progress, answers or in-game photos anywhere. Clearing the browser's data, or deleting the
> app, deletes your progress.
>
> *For grown-ups:* the web version is hosted on GitHub Pages, so GitHub sees an ordinary web visit when the
> page loads. The game itself makes no network requests.

**Done when:** the statement is written, checked against the code, and placed where John chose.

## Mountains art and photo wiring — TODO
Generate 30 Mountains photos (6 animals x 5) and wire them in so Mountains gets the same collection, reveal and facts as Park, Forest and Lake.
**Effort:** medium · **Risk:** low — additive: animals already exist and work without photos; only the art counts and the fact lists are added.

```text
1. Art brief is written: docs/copilot-packages/06-mountains-biome-animals.md. Hand it to Copilot.
2. Generate 5 square variants per animal; convert PNG -> JPEG; name <animal-id>-<n>.jpg in public/assets/animals/.
3. Add each id with count 5 to PHOTO_VARIANT_COUNTS in src/data/animalPhotoVariants.ts.
4. Add 5 facts per animal to ANIMAL_FACTS in src/data/animalFacts.ts (NOT BONUS_FACTS).
5. Update the App test in src/App.test.tsx that expects no photo dialog for the Marmot (the table-driven
   biomeState.test.ts already handles animals with photos).
```

**Done when:** all six Mountains animals reveal a photo and a fact when photographed, and `npm run check` passes.

## Safari art and photo wiring — TODO
Generate 30 Safari photos (6 animals x 5) and wire them in, same as the Mountains task.
**Effort:** medium · **Risk:** low — additive: the animals already work without photos.

```text
1. Art brief is written: docs/copilot-packages/07-safari-biome-animals.md. Hand it to Copilot.
2. Generate 5 square variants per animal; convert PNG -> JPEG; name <animal-id>-<n>.jpg in public/assets/animals/.
3. Add each id with count 5 to PHOTO_VARIANT_COUNTS (src/data/animalPhotoVariants.ts).
4. Add 5 facts per animal to ANIMAL_FACTS (src/data/animalFacts.ts, NOT BONUS_FACTS).
5. No test change needed; biomeState.test.ts handles animals with photos.
```

**Done when:** all six Safari animals reveal a photo and a fact when photographed, and `npm run check` passes.

---

## Rainforest art and photo wiring — TODO
Generate 30 Rainforest photos (6 animals x 5) and wire them in, same as the Mountains and Safari tasks.
**Effort:** medium · **Risk:** low — additive: the animals already work without photos.

```text
1. Art brief is written: docs/copilot-packages/08-rainforest-biome-animals.md. Hand it to Copilot.
2. Generate 5 square variants per animal; convert PNG -> JPEG; name <animal-id>-<n>.jpg in public/assets/animals/.
3. Add each id with count 5 to PHOTO_VARIANT_COUNTS (src/data/animalPhotoVariants.ts).
4. Add 5 facts per animal to ANIMAL_FACTS (src/data/animalFacts.ts, NOT BONUS_FACTS).
5. No test change needed; biomeState.test.ts handles animals with photos.
```

**Done when:** all six Rainforest animals reveal a photo and a fact when photographed, and `npm run check` passes.

---

---

## Desert art and photo wiring — TODO
Generate 30 Desert photos (6 animals x 5) and wire them in, same as the Mountains, Safari and Rainforest tasks.
**Effort:** medium · **Risk:** low — additive: the animals already work without photos.

```text
1. Art brief is written: docs/copilot-packages/09-desert-biome-animals.md. Hand it to Copilot.
2. Generate 5 square variants per animal; convert PNG -> JPEG; name <animal-id>-<n>.jpg in public/assets/animals/.
3. Add each id with count 5 to PHOTO_VARIANT_COUNTS (src/data/animalPhotoVariants.ts).
4. Add 5 facts per animal to ANIMAL_FACTS (src/data/animalFacts.ts, NOT BONUS_FACTS).
5. No test change needed; biomeState.test.ts handles animals with photos.
```

**Done when:** all six Desert animals reveal a photo and a fact when photographed, and `npm run check` passes.


---

## Arctic art and photo wiring — TODO
Generate 30 Arctic photos (6 animals x 5) and wire them in, same as the Mountains, Safari and Rainforest tasks.
**Effort:** medium · **Risk:** low — additive: the animals already work without photos.

```text
1. Art brief is written: docs/copilot-packages/10-arctic-biome-animals.md. Hand it to Copilot.
2. Generate 5 square variants per animal; convert PNG -> JPEG; name <animal-id>-<n>.jpg in public/assets/animals/.
3. Add each id with count 5 to PHOTO_VARIANT_COUNTS (src/data/animalPhotoVariants.ts).
4. Add 5 facts per animal to ANIMAL_FACTS (src/data/animalFacts.ts, NOT BONUS_FACTS).
5. No test change needed; biomeState.test.ts handles animals with photos.
```

**Done when:** all six Arctic animals reveal a photo and a fact when photographed, and `npm run check` passes.


---

## Coral Reef art and photo wiring — TODO
Generate 30 Coral Reef photos (6 animals x 5) and wire them in, same as the Mountains, Safari and Rainforest tasks.
**Effort:** medium · **Risk:** low — additive: the animals already work without photos.

```text
1. Art brief is written: docs/copilot-packages/11-coral-reef-biome-animals.md. Hand it to Copilot.
2. Generate 5 square variants per animal; convert PNG -> JPEG; name <animal-id>-<n>.jpg in public/assets/animals/.
3. Add each id with count 5 to PHOTO_VARIANT_COUNTS (src/data/animalPhotoVariants.ts).
4. Add 5 facts per animal to ANIMAL_FACTS (src/data/animalFacts.ts, NOT BONUS_FACTS).
5. No test change needed; biomeState.test.ts handles animals with photos.
```

**Done when:** all six Coral Reef animals reveal a photo and a fact when photographed, and `npm run check` passes.


---

## Wetlands art and photo wiring — TODO
Generate 30 Wetlands photos (6 animals x 5) and wire them in, same as the Mountains, Safari and Rainforest tasks.
**Effort:** medium · **Risk:** low — additive: the animals already work without photos.

```text
1. Art brief is written: docs/copilot-packages/12-wetlands-biome-animals.md. Hand it to Copilot.
2. Generate 5 square variants per animal; convert PNG -> JPEG; name <animal-id>-<n>.jpg in public/assets/animals/.
3. Add each id with count 5 to PHOTO_VARIANT_COUNTS (src/data/animalPhotoVariants.ts).
4. Add 5 facts per animal to ANIMAL_FACTS (src/data/animalFacts.ts, NOT BONUS_FACTS).
5. No test change needed; biomeState.test.ts handles animals with photos.
```

**Done when:** all six Wetlands animals reveal a photo and a fact when photographed, and `npm run check` passes.


---

## Coastal art and photo wiring — TODO
Generate 30 Coastal photos (6 animals x 5) and wire them in, same as the Mountains, Safari and Rainforest tasks.
**Effort:** medium · **Risk:** low — additive: the animals already work without photos.

```text
1. Art brief is written: docs/copilot-packages/13-coastal-biome-animals.md. Hand it to Copilot.
2. Generate 5 square variants per animal; convert PNG -> JPEG; name <animal-id>-<n>.jpg in public/assets/animals/.
3. Add each id with count 5 to PHOTO_VARIANT_COUNTS (src/data/animalPhotoVariants.ts).
4. Add 5 facts per animal to ANIMAL_FACTS (src/data/animalFacts.ts, NOT BONUS_FACTS).
5. No test change needed; biomeState.test.ts handles animals with photos.
```

**Done when:** all six Coastal animals reveal a photo and a fact when photographed, and `npm run check` passes.


---

## Grassland art and photo wiring — TODO
Generate 30 Grassland photos (6 animals x 5) and wire them in, same as the Mountains, Safari and Rainforest tasks.
**Effort:** medium · **Risk:** low — additive: the animals already work without photos.

```text
1. Art brief is written: docs/copilot-packages/14-grassland-biome-animals.md. Hand it to Copilot.
2. Generate 5 square variants per animal; convert PNG -> JPEG; name <animal-id>-<n>.jpg in public/assets/animals/.
3. Add each id with count 5 to PHOTO_VARIANT_COUNTS (src/data/animalPhotoVariants.ts).
4. Add 5 facts per animal to ANIMAL_FACTS (src/data/animalFacts.ts, NOT BONUS_FACTS).
5. No test change needed; biomeState.test.ts handles animals with photos.
```

**Done when:** all six Grassland animals reveal a photo and a fact when photographed, and `npm run check` passes.


---

## Taiga art and photo wiring — TODO
Generate 30 Taiga photos (6 animals x 5) and wire them in, same as the Mountains, Safari and Rainforest tasks.
**Effort:** medium · **Risk:** low — additive: the animals already work without photos.

```text
1. Art brief is written: docs/copilot-packages/15-taiga-biome-animals.md. Hand it to Copilot.
2. Generate 5 square variants per animal; convert PNG -> JPEG; name <animal-id>-<n>.jpg in public/assets/animals/.
3. Add each id with count 5 to PHOTO_VARIANT_COUNTS (src/data/animalPhotoVariants.ts).
4. Add 5 facts per animal to ANIMAL_FACTS (src/data/animalFacts.ts, NOT BONUS_FACTS).
5. No test change needed; biomeState.test.ts handles animals with photos.
```

**Done when:** all six Taiga animals reveal a photo and a fact when photographed, and `npm run check` passes.


---

## Volcanic Highlands art and photo wiring — TODO
Generate 30 Volcanic Highlands photos (6 animals x 5) and wire them in, same as the Mountains, Safari and Rainforest tasks.
**Effort:** medium · **Risk:** low — additive: the animals already work without photos.

```text
1. Art brief is written: docs/copilot-packages/16-volcanic-highlands-biome-animals.md. Hand it to Copilot.
2. Generate 5 square variants per animal; convert PNG -> JPEG; name <animal-id>-<n>.jpg in public/assets/animals/.
3. Add each id with count 5 to PHOTO_VARIANT_COUNTS (src/data/animalPhotoVariants.ts).
4. Add 5 facts per animal to ANIMAL_FACTS (src/data/animalFacts.ts, NOT BONUS_FACTS).
5. No test change needed; biomeState.test.ts handles animals with photos.
```

**Done when:** all six Volcanic Highlands animals reveal a photo and a fact when photographed, and `npm run check` passes.


---

## Alien Planet art and photo wiring — TODO
Generate 30 Alien Planet photos (6 imaginary animals x 5) and wire them in, same as the other biome art tasks.
**Effort:** medium · **Risk:** low — additive: the animals already work without photos.

```text
1. Art brief is written: docs/copilot-packages/17-alien-planet-biome-animals.md. Hand it to Copilot.
2. Generate 5 square variants per animal; convert PNG -> JPEG; name <animal-id>-<n>.jpg in public/assets/animals/.
3. Add each id with count 5 to PHOTO_VARIANT_COUNTS (src/data/animalPhotoVariants.ts).
4. Add 5 facts per animal to ANIMAL_FACTS (src/data/animalFacts.ts, NOT BONUS_FACTS).
5. No test change needed; biomeState.test.ts handles animals with photos.
```

**Done when:** all six Alien Planet animals reveal a photo and a fact when photographed, and `npm run check` passes.

---

## Confirm no blank band on a real tall phone — TODO
The band seen at 1080x2400 was a test artifact (window larger than the virtual display skewed the safe-area maths); safe-area insets are now capped at 12%. Confirm on John's phone.
**Effort:** medium · **Risk:** low — layout only, but a quick fix pushed the dock off screen.

```text
Looked at 720x1600 shots (fine). Needs a look on the real phone, or the crash log via Wireless debugging.
1. Reproduce: godot/tests/shots_phone.tscn -- <out_dir> 1080 2400 tall (see the script for args).
2. Make the scroll area take the spare height without forcing its full content height.
3. Re-shoot at 1080x2400, 720x1280 and 1080x1920. Keep the build private (D-2026-11-29-godot-private-for-now).
```

**Done when:** the 1080x2400 screenshots show no blank band, the dock stays visible, and `npm run check:godot` passes.

---

## Read the Android crash log via Wireless debugging — TODO
The Android build crashed a lot on John's Pixel and the real error message has never been read.
**Effort:** low · **Risk:** low — reading a log; any fix it points to is rated separately.

```text
Blocked on John pairing Wireless debugging (since 2026-11-29; chase 2026-12-06). Static fixes shipped 2026-11-05 (D-2026-12-02-godot-phone-hardening) without a log. The phone must be on
the same home Wi-Fi as this computer; Tailscale alone is usually not enough.
1. Phone: Settings > About phone, tap "Build number" 7 times, then Developer options > Wireless debugging on.
2. "Pair device with pairing code": John gives that address:port and code, plus the address:port on the main
   Wireless debugging page. Do not record the pairing code in any file.
3. ~/Android/Sdk/platform-tools/adb pair <ip:pairport> <code>; adb connect <ip:port>.
4. Install godot/build/android/WildlifeExplorer.apk (adb install -r), adb logcat -c, run the game, reproduce,
   adb logcat -d and read the crash.
5. adb disconnect, and remind John to turn Wireless debugging off.
```

**Done when:** the latest build has been run on the phone with the log being read, and either the crash cause is recorded or no crash occurred.

---

## Install the Godot Windows/Android builds and report back — TODO
Latest builds are ready to try privately: `godot/build/android/WildlifeExplorer.apk` and the Windows exe.
**Effort:** low · **Risk:** low — private testing only, nothing published.

```text
1. Send both builds to John's devices by Tailscale Taildrop (no public link, D-2026-11-29-godot-private-for-now).
2. John installs them, plays: Start, Park, Camper -> a biome, camera, mini games, sound; taps, scrolling, no crashes.
3. John reports what crashed, looked wrong or felt wrong; log each as a task.
```

**Done when:** John has run both builds and reported back, and any problems are logged on the board.

---

## Indie reviews the local-AI wording suggestions — TODO
`docs/reports/2026-12-09-text-review.md`: a local AI read all 478 game texts for ages 8 to 14. Suggestions only; nothing was changed.
**Effort:** low · **Risk:** low — wording only, and Indie decides each one. (Touches Canon wording: see the "Catch the Butterfly" and "Capture the Lost Puppy" photo tips, which read like taking an animal.)

```text
1. Indie (with a grown-up) reads the report and accepts or ignores each suggestion.
2. Accepted changes go in src/data/*.ts, then `npm run godot:data` to refresh godot/data/game_data.json.
```

**Done when:** each flag is accepted or ignored, and `npm run check` and `npm run check:godot` pass.

---

## Try the Android app's new crash notice — TODO
Latest APK shows "The app closed unexpectedly last time" with a Copy report button after an unclean exit.
**Effort:** low · **Risk:** low — private testing only.

```text
1. Install the APK (sent by Taildrop), play, and let it crash once.
2. Open the app again: a notice appears. Tap Copy report and paste it to Claude.
3. Claude reads the clues and fixes the cause.
```

**Done when:** a pasted report has been read and the cause is recorded, or the app no longer crashes.
