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

## Try the Godot web build in a browser and decide where to host it — TODO
The Godot port has been checked with headless tests and rendered screenshots, but not run as a web build in a browser (it needs HTTPS) or on a touch device.
**Hosting is on hold:** John does not want it online or public yet (D-2026-11-29-godot-private-for-now).
**Effort:** medium · **Risk:** medium — hosting choice is the user's call, and the web build is about 85 MB (45 MB data + 39 MB engine).

```text
1. scripts/build-godot-web.sh, then serve godot/build/web over HTTPS (or http://localhost on the same machine).
2. Open it on a phone and a desktop: tap through Start, Park (quest), Camper -> a biome, camera, mini games; listen for sound.
3. Fix anything that looks or feels wrong. Then decide: host beside the web game on GitHub Pages, or keep it as a local build.
```

**Done when:** the web build has been played on a real device, the user has chosen a hosting option, and `npm run check` and `npm run check:godot` pass.


---

## Tall phones: blank band under the Godot screens — TODO
Scroll area in `godot/scripts/screen.gd` does not use the extra height on 1080x2400 screens.
**Effort:** medium · **Risk:** low — layout only, but a quick fix pushed the dock off screen.

```text
Waiting on: John's phone result for the latest Android build (since 2026-11-29; chase 2026-12-06).
1. Reproduce: godot/tests/shots_phone.tscn -- <out_dir> 1080 2400 tall (see the script for args).
2. Make the scroll area take the spare height without forcing its full content height.
3. Re-shoot at 1080x2400, 720x1280 and 1080x1920. Keep the build private (D-2026-11-29-godot-private-for-now).
```

**Done when:** the 1080x2400 screenshots show no blank band, the dock stays visible, and `npm run check:godot` passes.

---

## Read the Android crash log over Wireless debugging — TODO
The Android build crashed a lot on John's Pixel and the real error message has never been read.
**Effort:** low · **Risk:** low — reading a log; any fix it points to is rated separately.

```text
Waiting on: John, to turn on Wireless debugging (since 2026-11-29; chase 2026-12-06). The phone must be on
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
