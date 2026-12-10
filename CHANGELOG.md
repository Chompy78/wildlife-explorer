# Wildlife Explorer — Changelog

> One line per change, **newest first**. *Why* lives in `DECISIONS.md`; the messy middle in `docs/sessions/`.
> This file existed as an empty stub before 2026-07-20 — the entries below are a backfill from
> `docs/sessions/WILDLIFE_EXPLORER_SESSION_LOG_2026-07-20.md` and `MILESTONE_5_NOTES.md`, not
> contemporaneous logging.

- 2026-12-10 fix(godot): reading a damaged save no longer throws (wrongly typed values and huge photo counts are handled in `GameLogic.migrate`); throwaway buttons freed on every camera tap, small animal icons decoded at 256 px, bold font cached (from the crash audit); reduced motion is one shared check (`UI.reduced_motion()`) and buttons, dock and sound toggle carry screen-reader names
- 2026-12-10 test: new Godot suites `robust_test` (229 checks, corrupt saves, missing images), `a11y_test` (9) and `parity` (4275 checks comparing 1642 web-made cases with the Godot rules; 3 known save-migration differences listed in `docs/reports/2026-12-10-parity-findings.md`)
- 2026-12-10 fix(web): a disabled or full browser storage no longer crashes load, save or clear; duplicate animal and location ids in old saves are dropped on load (`src/state/saveStorageFailure.test.ts`)
- 2026-12-10 docs: `docs/reports/2026-12-10-fact-check.md` (two local AIs checked 360 of 367 facts and quiz items; suggestions only, all [VERIFY], nothing edited; `scripts/review-facts-local-ai.py`); reports from a helper sweep: Android crash audit, web review (wording like "Catch the Butterfly" left for Indie), robustness and parity findings; gap list and Indie guide [VERIFY] items resolved where possible
- 2026-12-09 docs: AGENTS.md trimmed to a pointer at the shared STANDARD.md (removed copied options lettering, fix depth, old Technical Access text, and the "multiple sessions not a real scenario" note, which STANDARD section 6 supersedes); John approved V2 in chat
- 2026-12-09 test: `src/state/godotParity.test.ts` fails if the Godot save schema version or the exported `game_data.json` (animals, biomes, roles) drifts from the web code, part of `npm run check`
- 2026-12-09 fix(godot): mini games had a dead "Next" button (a lambda copied an empty Callable) so only the first round ever played in Who Am I?, Spot the Animal, Where Do I Live?, Count Them Up and Day or Night?; Memory Match now shows the second card of a wrong pair before the pause (regression test `godot/tests/nextround.tscn`, fails on the old code)
- 2026-12-09 feat(godot): the app now records its own crash clues: a "running" flag, breadcrumbs per screen, and file logging; if the last run did not end cleanly, the next start shows "The app closed unexpectedly last time" with a Copy report button (`autoload/diag.gd`, `scripts/crash_notice.gd`, `D-2026-12-09-godot-self-diagnosing-crashes`), so a phone crash can be read without a cable
- 2026-12-09 test(godot): scripted full play-through (`godot/tests/playthrough.tscn`, 29 steps from a fresh save: role, Lost Puppy quest, Wild Camper, all 13 biomes with every animal photographed, all 7 mini games, journal, album, save and reload) now part of `npm run check:godot`
- 2026-12-09 docs: `docs/godot-gaps.md` (what the web version has that Godot lacks; task graduated from the SOON board), `docs/GODOT_FOR_INDIE.md` (how to add animals and build in the Godot version), `docs/reports/2026-12-09-text-review.md` (local AI wording check of 478 game texts for ages 8 to 14, suggestions only; `scripts/review-text-local-ai.py`); AI.md save schema corrected from 9 to 15
- 2026-12-09 docs: Unstick sweep (Claude Code helper from home-server-setup, John's request 9 Dec): `npm run check` passes (306 tests) and `npm run check:godot` passes (419 checks); privacy statement steps 1-2 done (code checked: no network calls; draft text in the NOW task), its placement put to John; SOON task added to list web features the Godot version lacks.
- 2026-12-07 docs: decision briefs (`docs/decision-briefs.md`, home-server agent queue); John took both as recommended (`D-2026-12-07-decision-briefs-round-1`): Godot stays a local build, privacy statement promoted to NOW. AGENTS.md gained an "Ultimate goal" section.
- 2026-12-06 docs: AGENTS.md gained an "Agent queue" section (what the home-server agent queue suits and what it got wrong; John approved)
- 2026-12-06 docs: comma added in the README's list of locations (Claude, via the home-server agent queue, job 20261206-134731-958bc503; Codex checked, John approved)
- 2026-12-02 fix(godot): safe-area insets capped at 12% so a bad reading can never shrink a screen; blank band on tall screens traced to the test window, not the game; board and decision log updated for private-only Godot and phone hardening
- 2026-11-29 docs: session log for the Godot and phone-fix work, and the decision that the Godot version stays private for now
- 2026-11-05 fix(godot): extra room under the last button on mini-game and role screens so it is not clipped; shorter sound button label
- 2026-11-05 fix(godot): Tutorial Park now has a row of large location buttons above the map (pins could sit below the fold on phones, so tapping a place seemed to do nothing); screens refit if the window size changes; phone-shape screenshot test added (godot/tests/shots_phone.tscn); web save-robustness tests added (306 tests)
- 2026-11-05 fix(godot): phone build round 3 — picture cache capped (40 pictures / 48 MB), save loading survives missing or damaged files and saves atomically, screens avoid the camera cutout and gesture bar, bigger buttons, keep-screen-on, and a random-tap stress test (godot/tests/monkey.tscn, 1,600+ taps clean)
- 2026-11-05 fix(godot): more phone-crash hardening — sound built on first use and ambient beds on a background thread, callbacks skip freed screens, shutter fires on touch-down, larger camera and mini-game buttons, mini-game timers stop if the screen is left
- 2026-11-05 fix(godot): phone taps and crashes — scroll tolerance so taps survive finger drift, larger park pins that fire on touch-down and stay on the map, no mipmaps and smaller default image size, lighter blur, guarded map resize (static audit; real crash log still needed)
- **2026-10-28 · fix(ui): walkthrough of the remaining screens** — Opened the Park, Forest, Camper hub, photo
  reveal, Journal, destination planner and the other four mini games at phone width. Fixed: picked answers
  in the quiz-style mini games turned pale but kept white text (unreadable; now dark text); the Camper hub
  and Journey Planner still said "Preview only" / "Other destinations remain previews" although every
  destination is playable (now "Ready to visit"); Camper stations are kept clear of the floating buttons.
  Not opened: Mountains, and the Park and Forest beyond their arrival views.

- **2026-10-28 · fix(ui): phone-width and hover fixes from a full walkthrough** — Opened every biome, the camera
  and the mini games in 390px-wide frames. Fixed: the floating camera/journal/info buttons covered the first
  location card (now padded clear) and drew on top of open panels (panels now sit above them); hovering a
  secondary button, location card or role card turned it dark green with dark text (hover now keeps the
  light colours); the camera's mood and zoom rows were too tall on a phone (now compact); Count Them Up
  tiles were too tall on a phone. All 13 biomes use one screen, and twelve of them were opened by eye
  (Desert, Arctic, Coral Reef, Wetlands, Coastal, Grassland, Taiga, Volcanic Highlands, Alien Planet, Lake,
  Rainforest, Safari); Mountains was not opened separately.

- **2026-10-28 · fix(ui): readable photo tips, tidier mini game grids; browser check now works** — Found by
  looking at the running app: the photography tip and Great Shots text were dark on the dark green photo
  buttons (now light), and the Memory Match / Spot the Animal grids stretched too wide (now capped). The
  browser tools can see the dev server over the Tailscale address (they run on another machine), so Alien
  Planet, the camera zoom/Perfect feedback and the Mini Games menu and Memory Match were checked by eye.
  The other biome screens share the same component and were not each opened.

- **2026-10-28 · feat(godot): private Android build** — `scripts/build-godot-android.sh` exports an APK (arm64,
  about 76 MB, signed with the debug key, package `com.chompy78.wildlifeexplorer`, owl-photo icon) for installing
  on a phone by hand. Checked with the Android tools (package, architecture, signature); not yet installed on a
  phone. Not published anywhere.

- **2026-10-28 · feat(godot): private Windows build** — `scripts/build-godot-windows.sh` exports the Godot version as a
  single Windows .exe (about 155 MB, 83 MB zipped; shows as a phone-shaped window). Chosen instead of hosting it
  publicly. Not run on Windows yet (no Windows or Wine here); the same project passes `npm run check:godot`.

- **2026-10-28 · feat(godot): full Godot 4 port of the game in `godot/`** — every screen and rule of the web
  game rebuilt in Godot (Start, roles, Park with the Lost Puppy quest, Forest, Wild Camper, all 13 biomes,
  camera with Perfect/streak/zoom/mood, photo reveal, Journal and album, quizzes, seven mini games, synthesized
  sound). Portrait-first UI with a bottom dock. Game data is generated from the TypeScript tables
  (`npm run godot:data`); `npm run check:godot` runs 419 headless checks plus a smoke test of 158 screens and
  overlays. Also fixed in both versions: Memory Match, Pattern Parade, Spot the Animal and Count Them Up could
  pick two animals with the same emoji (two turtles), making a round ambiguous. Verified from rendered
  screenshots, not yet in a browser (web export needs HTTPS) or on a device. Why:
  `D-2026-10-28-godot-port`.

- **2026-10-28 · feat(camera, minigames): optional camera zoom and three more Mini Games** — Camera panel
  Zoom dial (Wide / Close / Macro: faster sweep, smaller glowing zone, more points) with a running visit
  score; Wide stays the default and nothing about the photo collection changes. Mini Games: Pattern Parade,
  Count Them Up, Day or Night? (seven in all). Not checked by eye. Why:
  `D-2026-10-28-camera-zoom-more-minigames`.

- **2026-10-28 · feat(alien-planet, minigames, camera): Alien Planet, Mini Games and livelier photos** —
  Alien Planet is playable (Crystal Meadow / Floating Islands / Glowing Caves, six imaginary animals, no photo
  art yet; schema 14 -> 15). New Mini Games screen from the Start screen: Memory Match, Who Am I?, Spot the
  Animal, Where Do I Live? (calm, no timer, no rewards, nothing saved). Camera: shutter flash, Perfect
  bullseye, Great Shot streak and best streak (display only). Art brief 17 and a board task. Not checked by
  eye. Why: `D-2026-10-28-alien-planet-minigames-photo-fun`.

- **2026-10-28 · feat(biomes): the remaining eight biomes are playable (no photo art yet)** — Desert, Arctic,
  Coral Reef, Wetlands, Coastal, Grassland, Taiga and Volcanic Highlands, each with three sections and six
  animals (48 new animals), a "Travel to ..." button, a Journal tab, an ambient bed and a background colour.
  All added through the registry. Save schema 13 -> 14 (eight new remembered-section fields). Eight art
  briefs (`docs/copilot-packages/09`-`16`) and eight board tasks. Alien Planet stays preview-only. Not
  checked by eye. Why: `D-2026-10-28-remaining-biomes`.

- **2026-10-28 · feat(rainforest): Rainforest is now playable (no photo art yet)** — Rainforest Arrival
  screen with Forest Floor / Canopy Walk / River Bank (Tapir, Poison Dart Frog, Sloth, Scarlet Macaw,
  Capybara, Green Iguana), "Travel to Rainforest" in the Journey Planner, a Rainforest Journal tab and an
  ambient bed. Added through the new registry: one entry plus type lines. Save schema 12 -> 13
  (`rainforestLocation`); the migration's valid-animal list is now derived from `animals.ts`. Brief for the
  art: `docs/copilot-packages/08-rainforest-biome-animals.md`. Not checked by eye. Why:
  `D-2026-10-28-rainforest-biome`.

- **2026-10-28 · docs(art): Safari art brief** — `docs/copilot-packages/07-safari-biome-animals.md`, same shape as the Mountains brief (master prompt, subject lines, modifiers, 30 trigger lines, exact animal ids as filenames). The Mountains/Safari art board tasks now point at their briefs and drop a test reference made stale by the registry refactor.

- **2026-10-28 · refactor(biomes): one registry drives Lake, Mountains and Safari** — `src/data/biomes.ts`
  replaces nine per-biome files (location data, state modules, screen wrappers); a generic `BiomeScreen`,
  `biomeState.ts`, Journal tab generator, camper travel button and migration loop read from it. No
  behaviour change: all existing biome tests pass unchanged, save field names and schema version 12 are
  kept, so saves load as before. New `biomes.test.ts` guards registry entries. Why:
  `D-2026-10-28-biome-registry`. Graduated "Biome registry refactor" from `docs/TASK_BOARD_NOW.md`.

- **2026-10-28 · feat(safari): Safari is now playable (no photo art yet)** — Safari Arrival screen with
  Waterhole / Open Plains / Acacia Grove (African Elephant, Hippo, Zebra, Giraffe, Meerkat, Lilac-breasted
  Roller), "Travel to Safari" in the Journey Planner, a Safari tab in the Journal, and a dry-savanna ambient
  sound. Emoji only for now. Save schema 11 -> 12 (`safariLocation`, `'safari'` play area). Not checked by
  eye. Why: `D-2026-10-28-safari-biome-go-ahead`.

- **2026-10-28 · docs(art): Mountains art brief** — `docs/copilot-packages/06-mountains-biome-animals.md`: master prompt, subject lines, variation modifiers and trigger list for the 30 Mountains photos, using exact animal ids as filenames (avoids the Lake batch's `heron-*` rename). Handoff for the "Mountains art and photo wiring" board task.

- **2026-10-28 · feat(mountains): Mountains is now playable (no photo art yet)** — Mountain Arrival screen
  with Rocky Trail / Alpine Meadow / Lookout Ridge (Mountain Goat, Marmot, Pika, Mountain Hare, Golden
  Eagle, Mountain Bluebird), reached via "Travel to Mountains" in the Journey Planner, with a Mountains tab
  in the Journal. No photos exist for these animals, so they show emoji and award no collectible photos;
  the fun fact appears in the message box instead. Save schema 10 -> 11 (`mountainLocation`, `'mountains'`
  play area). Lake and Mountains now share `BiomeScreen` / `photographBiomeAnimal`. Not checked by eye.
  Why: `D-2026-10-28-mountains-biome-go-ahead`.

- **2026-10-28 · feat(audio): quiet ambient habitat sound + top-bar Sound toggle** — a slow, very quiet
  filtered-noise bed per habitat (park breeze, forest rustle, lapping lake, high mountain wind), synthesized
  like the effects, starting only after a tap and following the same mute switch. `Sound on/off` now sits in
  the Park, Forest and Lake top bars as well as the Camera panel, all kept in step. Graduated from
  `docs/TASK_BOARD_SOMEDAY.md`.

- **2026-10-28 · feat(lake): Lake is now playable** — Lake Arrival screen with Shoreline / Open Water /
  Reeds & Shallows (Great Blue Heron, Beaver, Loon, Rainbow Trout, Dragonfly, Painted Turtle), reached via
  "Travel to Lake" in the Wild Camper's Journey Planner. 30 banked photos moved into
  `public/assets/animals/` (`heron-*` renamed `great-blue-heron-*`), 5 facts per animal, a Lake tab in the
  Journal. Save schema 9 -> 10 (`lakeLocation`, `'lake'` play area; older saves migrate cleanly). Lake
  animals are excluded from the tutorial's common-animal count. New tests for state, migration and the
  travel-and-photograph flow. Not checked by eye (browser could not reach the dev server). Why:
  `D-2026-10-28-lake-biome-go-ahead`. Graduated from `docs/TASK_BOARD_NEXT.md`.

- **2026-10-28 · feat(audio): synthesized sound effects with a mute toggle** — shutter click, Great Shot
  chime and new-photo chime via the Web Audio API (`src/audio/sound.ts`), played only on a tap. A
  "Sound on/off" button in the Camera panel; the choice persists in its own `localStorage` key, so no save
  schema change. Why: `D-2026-10-28-synthesized-audio-outside-save`. Removed from SOMEDAY.

- **2026-10-28 · feat(camera): day/dusk/night mood picker** — cosmetic only: a Day / Dusk / Night picker in
  the Camera panel re-tints the panel and flags animals whose `activeTime` matches ("Most active now").
  Held in component state, not saved (no schema change), and it never touches variant selection or Great
  Shot timing, so the "no duplicates, surprise reveal" collection design is intact. New
  `src/data/timeOfDay.ts`. Graduated from `docs/TASK_BOARD_NOW.md`.

- **2026-10-28 · chore(deps): vite 8.3.5 + vitest 4.1.12 — `npm audit` now clean** — bumped the two exact
  pins to clear the last 3 dev-tooling findings (vite, vitest/mocker, launch-editor). The local npm 9.2.0
  crashes on this lockfile ("edgesOut"), so the install ran via `npx npm@11`. `npm audit`: 0
  vulnerabilities; `npm run check` passes (130 tests).

- **2026-10-28 · chore(deps): in-range dev-dependency security updates** — `npm update` of nanoid,
  postcss, source-map-js and undici cut `npm audit` from 7 findings to 3. The remaining 3 (vite,
  vitest/mocker, launch-editor) need `npm audit fix --force`, which bumps outside the declared range, so
  they are left for a deliberate upgrade. All findings are dev tooling, not shipped code. `npm run check`
  passes (130 tests).

- **2026-07-30 · docs(process): PR-gated workflow deferred, staying on commit-straight-to-`main`** —
  `D-2026-07-21-branch-model`'s "CI gets added" revisit trigger fired once GitHub Actions was wired up,
  putting the question on `docs/TASK_BOARD_SOON.md` for an explicit user decision. Asked; the user said
  "don't introduce pr gated workflow for a while yet." `AGENTS.md`'s Branch model section now notes this
  was reconsidered and reaffirmed, not merely never revisited - the original revisit trigger (a second
  contributor, or a change too risky for a direct push) still stands for next time. Graduated from
  `docs/TASK_BOARD_SOON.md`. See `DECISIONS.md`'s `D-2026-07-30-pr-gate-still-deferred`.
- **2026-07-30 · fix(styles): restore 13 CSS rules truncated by a prior commit** — a concurrent session's
  commit already on `main` (the "photography tips"/`isNewFact` work) had silently truncated 13 long CSS
  rule values mid-token and appended a literal `[...]` marker in their place - e.g. `.role-card`'s
  `border-radi[...]` instead of `border-radius: 22px; ...`. This broke the production build outright
  (`lightningcss` failed to minify with "Unexpected token SquareBracketBlock") - `npm run test` and
  `typecheck` both still passed, since neither touches CSS syntax, so the break was silent until a real
  `npm run build`. Restored each affected rule's exact original value from the last known-good commit
  (`891c30f`); the genuinely new rules added in that same commit (`.photography-tip`,
  `.great-shots-progress`, the reveal-pop-in/badge-glow keyframes, `.reveal-new-fact`,
  `.new-fact-badge`) were untouched by the truncation and are unaffected. Found while merging in that
  commit to add this session's non-native-animal task below - `npm run check` now passes clean again.
- **2026-07-30 · feat(animals): a second non-native animal per biome** — added Grey Squirrel (Tutorial
  Park, Open Meadow, correct habitat: Forest) and European Starling (Forest biome, Fern Trail, correct
  habitat: Grassland), following the exact `Animal.nonNative`/`HabitatQuiz`/`reportedInvasiveSpecies`
  pattern set by the Red-eared Slider Turtle and Cane Toad. Both use competition-for-resources framing
  (out-competing native species for food/nesting sites), no hunting/harm-to-other-animals language, per
  the existing precedent. No photo art yet for either (same as the first two non-natives) - emoji only
  for now. Verified in a real browser: Grey Squirrel is photographable at Open Meadow and correctly
  triggers the habitat quiz with Forest as the right answer. Graduated from `docs/TASK_BOARD_SOON.md`.
- **2026-07-29 · feat(camera): binary blur + growing sweet-spot band** — simplified the Great Shot blur
  from a practice-count-floor/timing-nudge hybrid to a strict binary: blurry unless the shutter is
  pressed inside the sweet spot, crisp if it is. In exchange, the sweet-spot band itself now grows -
  starting narrow on a brand-new species, widening toward its difficulty tier's full ceiling over 5
  photos of that species (a full collection - the natural, reachable mastery point), plus a smaller,
  slower bonus that widens every species' band a little as a save's total photo count grows toward 60,
  so an experienced photographer gets a small edge even on an animal they've never shot before. Class/
  role effects still apply (Animal Researcher's eased difficulty picks a wider ceiling tier before this
  growth scales it). `PhotoReveal`'s `photographCount` prop replaced by a plain `showPhotoQuality`
  boolean, since photograph count no longer feeds the blur math directly. Found and fixed two bugs
  while building this: the sweep's 50ms tick was too coarse for the narrowest possible bands (~27ms
  true crossing time), risking the window being skipped entirely on unlucky tick alignment - tightened
  to 20ms (and `.focus-marker`'s CSS transition to match); and the species-mastery threshold was
  initially set to 8 photos, which is structurally unreachable since every animal caps at 5 collectible
  variants and the shutter disables once a collection completes - fixed to 5. See `DECISIONS.md`'s
  `D-2026-07-29-dynamic-focus-band` (extends `D-2026-07-29-focus-the-shot`, further simplifies
  `D-2026-07-28-timed-blur-and-photo-difficulty`'s blur model).
- **2026-07-29 · feat(camera): "focus the shot" replaces wandering + on/off pulse** — reworked the photo
  interaction after feedback that it "doesn't feel satisfying." Removed the in-frame wandering gate
  entirely — every animal is always visible and always shootable again, no more waiting for one to
  wander back. Replaced the binary on/off Great Shot glow with a continuously moving marker sweeping a
  small track under each animal's name, crossing a highlighted sweet spot twice per cycle; tapping the
  shutter always works, but lands a Great Shot only when the marker is inside the sweet spot at that
  instant. Sweep speed and sweet-spot width still vary by `photoDifficulty` (and by the Animal
  Researcher role bonus). `prefers-reduced-motion` falls back to the previous calm on/off glow, no
  moving element. Composes unchanged with the existing timed-blur system (same `greatShot` boolean).
  No save-schema change. See `DECISIONS.md`'s `D-2026-07-29-focus-the-shot` (supersedes
  `D-2026-07-28-photo-mode-wandering-animals`).
- **2026-07-29 · feat(park): portrait Park Map, user-supplied art** — replaced the landscape 3:2 Park Map
  (`park-map.png`, 3.28MB) with a new portrait 2:3 map the user generated and supplied
  (`park-map.jpg`, 1024×1536, converted to JPEG at quality 85, ~590KB — an 82% size reduction). All 6
  location pins re-tuned by eye against the new art; Whisper Grove nudged left to clear the floating
  action bar it was colliding with in the top-right corner. Fixed a real bug found while wiring this in:
  `object-fit: contain` alone let the map's box stretch wide on desktop (via `aspect-ratio: auto`),
  letterboxing the portrait image inside a wider box — since pins are positioned as a percentage of the
  *box*, not the visible image, this silently misaligned every pin except the ones sitting at exactly
  50% left. Fixed by keeping `.park-map` at the image's native 2:3 ratio everywhere (centered via
  `align-self: center` on desktop, full-width on the narrow-phone fallback) instead of letting it stretch
  and letterbox. Verified in a real browser at desktop and two phone-portrait sizes, plus that pin clicks
  still navigate and the hidden-Whisper-Grove message still shows correctly. See `DECISIONS.md`'s
  `D-2026-07-29-park-map-portrait`.
- **2026-07-29 · fix: port 2 more sweep-tasks.md fixes from PACT's review (backfill, rebase-before-push)** —
  Checked all 15 of PACT's `D-GH-2026-07-17-sweep-tasks-review-fixes` against this repo's simpler
  `sweep-tasks.md`; 11 don't apply (worktrees/PRs/review-tiers this repo doesn't have), 1 was already
  correct (no stale step-number references found). Ported the 2 that do apply: dropped/parked tasks now
  backfill from the remaining queue instead of silently shrinking the batch; direct-to-`main` commits in
  Steps 4 and 6 now pull --rebase first and retry once on a rejected push. See `DECISIONS.md`
  D-2026-07-29-sweep-tasks-queue-and-push-hardening.
- **2026-07-29 · fix: harden sweep-tasks.md's $ARGUMENTS batch-size parsing** — Ported PACT's 2026-07-17
  post-review fix (a stray digit in free-form text, e.g. a version number, could silently become the
  batch cap) that this repo's 2026-07-21 scaffold port had missed. Now requires a bare positive integer
  and nothing else. See `DECISIONS.md` D-2026-07-29-sweep-tasks-arguments-hardening.
- **2026-07-28 · feat(roles): first real bonus per explorer role** — the 6 explorer roles chosen at game
  start now do something: **Zoologist** gets a bonus fact (the animal's existing `funFact`) on the very
  first photo of a species; **Wildlife Photographer** gets a bonus 6th photo slot per animal, shown as an
  honest "coming soon" tile in the Photo Album until real art exists (see `docs/copilot-packages/
  05-bonus-photo-variants.md`); **Conservation Ranger** discovers double facts (10 total) for common
  animals; **Explorer** sees a still-locked location's real icon instead of a padlock on the Park Map;
  **Animal Researcher** gets an easier photo difficulty *and* double facts (10 total), both scoped to
  rare animals only (Rare Owl today); **Custom Character** stays a deliberate no-bonus placeholder for
  later. New `src/data/roleBonuses.ts` centralizes all role-eligibility checks. `animalFacts.ts` gained a
  50-fact bonus pool (5 per eligible animal) and `getLearnedFacts`/`getTotalFactCount` grew an
  `includeBonus` parameter. Found and fixed a real gap while wiring this up: `ForestScreen.tsx` had its
  own separate, un-refactored inline camera implementation that never received Photo Mode or per-animal
  difficulty in the first place — replaced with the shared `CameraPanel` component, so Forest now gets
  wandering animals, timed blur, and all 6 role bonuses for free, matching Park. No save-schema change.
  Verified all 5 active bonuses in a real browser. See `DECISIONS.md`'s `D-2026-07-28-explorer-role-bonuses`.
- **2026-07-28 · feat(camera): photo blur reacts to this shot's timing, glow difficulty varies per
  animal** — `getPhotoQualityStyle`/`getPhotoQualityLabel` (`src/data/photoQuality.ts`) now take an
  optional `greatShot` flag alongside the existing practice-count floor: landing the Great Shot glow
  nudges the displayed tier one step sharper, missing it nudges one step blurrier, clamped at both ends
  so a single miss never undoes practice progress and a beginner's lucky hit is never instantly
  "crisp and sharp" — timing matters, without a harsh-failure state. Each animal now has a
  `photoDifficulty: 'easy' | 'medium' | 'hard'` (`src/types/Animal.ts`, assigned per-species in
  `src/data/animals.ts`) driving its own Great Shot glow on/off pacing in `CameraPanel.tsx` (e.g. Duck is
  forgiving, Butterfly/Rare Owl are quick and tricky), replacing the old single shared 900ms/1500ms
  timer — composes with Photo Mode's existing per-animal in-frame gate, glow only cycles while an animal
  is actually in frame. No save-schema change. Verified in a real browser: an easy animal's glow visibly
  stays on longer than a hard one's, and a Great Shot vs. a missed-glow photo produce different blur on
  the reveal screen. See `DECISIONS.md`'s `D-2026-07-28-timed-blur-and-photo-difficulty`.
- **2026-07-28 · feat(camera): Photo Mode — animals wander in and out of frame** — `CameraPanel`'s static
  "always available" button list now gates on presence: each animal cycles in/out of frame on its own
  randomized timer (staggered so a group doesn't sync up), and the shutter is only enabled while an
  animal is actually in frame. Off-frame is never a failure — the button is disabled with encouraging
  copy ("X wandered off - wait for it to come back"), same visual language as an already-complete
  collection, per Canon's "no harsh failure". Composes unchanged with the existing pose-capture pulse
  (the "Great shot!" bonus still only matters while in frame). `prefers-reduced-motion` skips the gate
  entirely, falling back to pre-Photo-Mode always-available behavior. No save-schema change. Verified in
  a real browser under normal motion, emulated reduced motion, and a small viewport. Promotes the
  "Advanced photography features" 2026-07-25 roadmap item out of `docs/TASK_BOARD_NEXT.md`; the day/
  night layer stays deferred. See `DECISIONS.md`'s `D-2026-07-28-photo-mode-wandering-animals`.
- **2026-07-28 · fix(ui): action-bar buttons no longer clip off-screen on small maps** — the floating
  icon action bar (Camera/Quest/Clue/Discover/Progress/Journal/About) is an absolutely-positioned column
  inside the `.park-map`/`.forest-stage` box, which clips overflow. On narrow phones (and with both Clue
  and Discover showing) the column could be taller than the map box, silently hiding the bottom button(s)
  with no way to reach them — confirmed in a real browser at 320×480 (About was clipped). Fixed by
  anchoring `.action-bar` between `top` and `bottom` and adding `overflow-y: auto`, so it scrolls
  internally instead of clipping; verified all 7 buttons stay reachable down to 320×480, and desktop is
  visually unchanged. See `DECISIONS.md`'s `D-2026-07-28-action-bar-clipping-fix`.
- **2026-07-28 · docs: split docs/TASK_BOARD.md into NOW/SOON/NEXT/SOMEDAY** — Split by this project's own
  four existing bands into `TASK_BOARD_NOW.md`/`_SOON.md`/`_NEXT.md`/`_SOMEDAY.md`, matching `DECISIONS.md`'s
  already-split shape (this half had been missed, caught during a cross-project verification sweep).
  Updated all `.claude/commands/*.md` references to the new band-file names. See `DECISIONS.md`
  D-2026-07-28-wildlife-explorer-task-board-split.
- **2026-07-28 · docs: add 'technical access != scope' rule** — Added a "Technical Access ≠ Scope" section
  to `AGENTS.md`, retrofitted from a new standard-level rule in AI_templates (`AGENTS_TEMPLATE.md`/
  `AI_RULES.md` Rule 10), after direct testing on Home AI Server confirmed a session with broad,
  non-enforced access would cross into a different project's files if asked. See `DECISIONS.md`
  D-2026-07-28-technical-access-not-scope.
- **2026-07-26 · chore(claude-commands): rename `.claude/commands/` files with a `-code-` marker** — all
  seven command files renamed (`add-code-task.md`, `close-code-session.md`, `log-code-lesson.md`,
  `make-code-cold-plan-review.md`, `pick-code-task.md`, `run-code-task.md`, `sweep-code-tasks.md`) to
  disambiguate this git/PR-driven engineering family from a separate "-chat-" Skills family, matching
  `chompy78/PACT`/`chompy78/homelife`'s precedent. See `DECISIONS.md`'s `D-2026-07-26-code-command-marker`.
- **2026-07-25 · feat(journal): biome navigation and a real per-animal photo album** — the Journal now
  opens on a biome-select screen (Tutorial Park / Forest / Places & Rewards, each with a discovered
  count) instead of one long flat list. Every discovered animal with photo art gets a new "View Photos"
  button opening a grid of its 5 photo slots — the real collected photos, and a lock icon for each
  variant not yet collected. No save-schema change. See `DECISIONS.md`'s
  `D-2026-07-25-journal-biome-navigation-and-photo-album`.
- **2026-07-25 · feat(quiz): biome-completion Ranger Quiz and achievement** — finishing Tutorial Park now
  chains a short, encouraging 5-question trivia quiz (new `BiomeQuiz.tsx`, reusing `HabitatQuiz`'s modal
  pattern) after the existing "You unlocked the Wild Camper!" celebration, drawn from facts the player has
  learned with a fun-fact fallback so it's never short of content. Completing it — regardless of score —
  unlocks the new "Tutorial Park Ranger" achievement (new `achievements` save field, schema v8→v9), shown
  in a new Journal "Achievements" section. See `DECISIONS.md`'s `D-2026-07-25-biome-quiz-and-achievement`.
  This closes out the 2026-07-25 gameplay-excitement brainstorm's confirmed build order.
- **2026-07-25 · feat(camera): photo-quality progression and a pose-capture "Great shot!" pulse** — photos
  of a species now visibly sharpen with practice (new `photographCounts` save field, schema v7→v8, CSS
  blur/scale only — no new art), shown on the photo-reveal image specifically. The Camera panel's shutter
  buttons pulse with a soft golden glow on a timer; shooting anytime still always works, shooting during
  the pulse marks that photo a cosmetic "Great shot!" bonus (not persisted). The Lost Puppy reunion photo
  is exempt from the blur effect. See `DECISIONS.md`'s `D-2026-07-25-photo-quality-and-pose-capture`.
- **2026-07-25 · feat(journal): animal facts tied to photo variants, shown on reveal and in the Journal**
  — each of the 11 animals with photo art now has 5 kid-friendly facts, one per photo variant. Getting
  variant N reveals fact N as a "Did you know?" card in the photo reveal, and the Journal shows "X of 5
  facts learned" plus the facts themselves per animal. No new save state — a fact is learned iff its
  variant is already in `collectedPhotoVariants` (`src/data/animalFacts.ts`). First of a confirmed
  gameplay-excitement build order — see `DECISIONS.md`'s `D-2026-07-25-gameplay-excitement-brainstorm` and
  `docs/TASK_BOARD.md` for what's next (pose-capture timing + practice counter, then a biome quiz/
  achievement).
- **2026-07-25 · fix(ui): floating icon action bar, map fills the screen, separate clue button** —
  follow-up to the single-screen layout: the sidebar was still awkward and ate too much width. The action
  bar is now a compact column of icon-only round buttons floating over the map/content area instead of a
  fixed-width sidebar, so the map/grid uses the full play area on Park, Forest and Camper. A location's
  nearby clue now gets its own 🔍 button, separate from the Quest button (which shows only quest steps).
  Fixed a real overlap bug found while implementing this: the floating icons were briefly anchored to the
  whole play area and covered the location-strip text when it wrapped to two lines — fixed by nesting the
  action bar inside the specific map/content element on each screen instead. See `DECISIONS.md`'s amended
  `D-2026-07-25-single-screen-landscape-layout`.
- **2026-07-25 · feat(ui): single-screen landscape layout for Park/Forest/Camper** — no page scroll at
  common phone/tablet/laptop landscape sizes. Hero banner moved behind an "About" button; Camera/Quest/
  Discover/Progress/Journey Planner moved behind action-bar buttons that open them in a new generic
  `PanelModal.tsx`, reusing the Journal modal pattern. No orientation lock (layout-only); portrait phones
  fall back to a scrollable stack. See `DECISIONS.md`'s `D-2026-07-25-single-screen-landscape-layout`.
- **2026-07-25 · feat(park): illustrated Park Map with clickable location pins** — replaced
  `ParkScreen.tsx`'s plain grid of location button-cards with the generated `park-map.png` (1536x1024)
  and 6 percentage-positioned pins (`src/data/parkMapCoordinates.ts`), tuned by eye against the real art.
  Same underlying `goToLocation`/`visitLocation` navigation, no state changes. Fixed a real click bug
  found during verification: `transform` directly on the clickable pin button broke real mouse-coordinate
  clicks in browser testing (see `DECISIONS.md`'s `D-2026-07-25-park-map-pins`) — moved the transform to
  a non-interactive wrapper div instead. Verified in a real browser: all 6 pins navigate correctly, the
  hidden Whisper Grove message still shows pre-discovery, pins are keyboard-focusable, works at mobile
  width, zero failed network requests.
- **2026-07-25 · chore(assets): generated and banked Lake biome animal art** — all 30 images from
  `docs/copilot-packages/04-lake-biome-animals.md` (6 animals × 5 photo variants) converted PNG→JPEG
  (72.7MB→9.0MB, same treatment as the Park/Forest batch) and renamed to `<animal-id>-<variant>.jpg` in a
  new `public/assets/lake/` folder — banked, not wired into the game yet (Lake has no locations/data model
  until a future milestone), kept out of `public/assets/animals/` so nothing is accidentally live early.
- **2026-07-25 · docs(tasks): logged a task-board entry for photo "quality" progression** — user idea to
  have photos sharpen with practice (blur/crop effect on early attempts); logged with three design
  options and a recommendation, not yet implemented — see `docs/TASK_BOARD.md`.
- **2026-07-25 · fix(deploy): fixed the first GitHub Pages deploy failing at configure-pages** — the
  workflow's first run failed with `HttpError: Not Found` fetching the Pages site config, a known
  chicken-and-egg issue on a brand-new Pages setup. Added `enablement: true` to
  `actions/configure-pages@v5` so it enables Pages itself instead of failing.

- **2026-07-25 · feat(deploy): shipped GitHub Pages deployment** — the game now deploys automatically to
  `https://chompy78.github.io/wildlife-explorer/` on every push to `main`
  (`.github/workflows/deploy.yml`), gated behind the full `npm run check` suite so a broken build/test
  can never reach the live site. Set `vite.config.ts`'s `base: '/wildlife-explorer/'` for the Pages
  project-site subpath, which broke every hardcoded `src="/assets/..."` image reference (root-relative
  paths that worked in dev but would 404 once deployed) — fixed with a new `assetUrl()` helper
  (`src/assetUrl.ts`, wraps `import.meta.env.BASE_URL`) used everywhere instead of raw string literals,
  across `ParkScreen.tsx`, `ForestScreen.tsx`, `CamperScreen.tsx`, and `animalPhotoVariants.ts`'s two
  URL-building functions. Verified for real, not just configured: built the production bundle, served
  `dist/` under the actual subpath, confirmed every image asset (hero images, an animal photo, the
  favicon) returns 200 and the *old* un-prefixed path now 404s, then did a full real-browser walkthrough
  with zero failed network requests. Note for local dev: `base` also changes the dev server's own URL —
  `npm run dev` now serves at `/wildlife-explorer/`, not the root (documented in `AI.md`). One manual step
  remains outside git's reach: enabling "Source: GitHub Actions" in the repo's Pages settings once.

- **2026-07-25 · docs(copilot-handoff): fixed Package 04's Rainbow Trout variants looking near-identical**
  — the user reported the 5 generated trout photos barely differed. Root cause: the 4 variant modifiers
  used across the whole Lake package vary time-of-day *lighting* (morning/golden-hour/overcast/dappled),
  which barely registers once a subject is filtered through water — trout was the only fully-underwater
  animal in the batch. Gave it a separate modifier set that varies water clarity/colour, camera angle,
  motion, and framing distance instead (clear vs murky water, close-up on scales, viewed from below with
  bubbles, etc.) — axes that actually read as different underwater. The other 5 Lake animals are
  above-water subjects in normal open-air light, so their original modifiers are unaffected.

- **2026-07-25 · docs(copilot-handoff): reformatted Package 04 to match the original Package 02
  structure** — the user had an earlier copy of `02-animal-portraits.md` (from before it evolved into
  the 5-photo-variant mechanic) and wanted Package 04 laid out the same way: numbered `## 0. Context` /
  `## Track A` / `## Track B` sections and an `| Animal id | Filename | Subject line |` table. Restructured
  Package 04 to match while keeping the actual content correct — the table now covers the base shot per
  animal, with a second small table for the 4 variant modifiers, since Lake's art still needs 5 photos
  per animal (not 1) to match the shipped mechanic's shape.

- **2026-07-25 · docs(copilot-handoff): revised Package 03's Park Map prompt with explicit per-zone
  landmarks** — the original prompt described rough positions ("left side," "top-center") without
  concrete visual anchors, making pin placement hard to eyeball against the generated art. Rewrote with
  one clear landmark per zone (welcome sign, round pond, gnarled ancient tree, etc.) and added a
  "generate 2-3 alternates" recommendation, since a 6-zone map composition is meaningfully harder to get
  right in one shot than a single animal portrait was.

- **2026-07-25 · docs(copilot-handoff): added Package 04 — Lake biome animal art prep** —
  `docs/copilot-packages/04-lake-biome-animals.md` specs 6 animals (Great Blue Heron, Beaver, Rainbow
  Trout, Loon, Dragonfly, Painted Turtle) across 3 proposed sections (Shoreline, Open Water, Reeds &
  Shallows), 5 photo variants each — 30 images total, same master-prompt + 4-variation-modifier pattern
  as the Park animals. Pure art prep: Lake has no gameplay built yet (preview-only destination, no
  locations/data model), so this produces no code changes today — ready to convert/wire in whenever a
  future milestone builds Lake out for real. Not yet run through Copilot.

- **2026-07-25 · feat(gameplay): wired a Lost Puppy reunion photo into the collection mechanic** — the
  5 generated `lost-puppy-*.jpg` images existed but were unused since Lost Puppy (`rarity: 'quest'`)
  never goes through the camera flow the mechanic hooks into. `completeLostPuppyQuest()` (`questState.ts`)
  now awards a random uncollected variant directly as a reunion keepsake, and `QuestPanel`'s "Reunite
  Puppy" button diffs `collectedPhotoVariants` (same pattern `ParkScreen`/`ForestScreen` already use) to
  trigger `PhotoReveal` via a new `onPhotoReveal` prop. Fixed a related latent bug while wiring this in:
  `completeLostPuppyQuest()`'s guard didn't check `quest.completed`, so a second call (only reachable in
  theory today — the UI hides the button after completion) would have silently awarded a second random
  photo; added the missing check, matching every sibling quest-step function's existing guard pattern.
  All 11 animals with generated art now have working photo collection. Verified with 2 new tests plus a
  real-browser screenshot of the actual reunion reveal.

- **2026-07-25 · feat(gameplay): implemented the multi-photo collection mechanic** — 10 animals (Duck,
  Frog, Butterfly, Rabbit, Lizard, Park Bird, Rare Owl, Forest Wren, Forest Wallaby, Forest Beetle) now
  each have 5 real collectible photo variants instead of a single portrait. Photographing picks a random
  *uncollected* variant only — `pickRandomUncollectedVariant()` makes duplicates structurally impossible,
  not just unlikely — and once all 5 are collected, the Camera Panel/Forest photo buttons disable with a
  "collection complete" label instead of offering a no-op retake. A new `PhotoReveal.tsx` modal (reusing
  the `useModalFocus` pattern already built for `HabitatQuiz`/`CompletionCelebration`) shows the newly
  collected photo at a real size (~320px) with a "New photo!" moment and progress count — the modal
  choice was deliberate: with duplicates impossible, every trigger is guaranteed to be genuinely new
  content, which removes the usual "modals get old fast" objection. The Journal now shows a thumbnail of
  a collected variant plus "X of Y photos collected" with progress dots instead of a static emoji/icon,
  and the Camera Panel/Forest screen/Photo Wall all show small thumbnails too. New
  `collectedPhotoVariants: string[]` save field bumped `CURRENT_SAVE_SCHEMA_VERSION` to 7 (migration
  updated). Lost Puppy was deliberately excluded despite having 5 generated variants — it's completed via
  a separate quest flow that never calls the photograph function the mechanic hooks into; wiring it in is
  logged as a follow-up on `docs/TASK_BOARD.md` rather than shipped half-working. Verified with 7 new
  tests (no-duplicate guarantee, cap-at-total, migration filtering) plus a full real-browser walkthrough:
  camera thumbnails, the reveal modal on first photo, repeated retakes advancing 2/5 → 5/5, the button
  disabling at completion, and the Journal showing 5 filled progress dots.

- **2026-07-25 · chore(assets): switched animal art from one portrait per animal to 5 numbered photo
  variants each** — the user clarified the previously-discarded variation-set alternates weren't meant to
  be discarded: they're meant to be randomly selectable "photos" the player can collect across repeat
  sightings. Restored the 39 variant files deleted in the previous cleanup from git history (`git show
  <commit>:<path>`, not a working-tree revert), combined with 5 newly-uploaded files that completed the
  missing variants for butterfly/rabbit/lost-puppy (every animal now has exactly 5: 1 base + 4 style
  alternates). Converted all 55 to JPEG quality 85 at full 1254px and renamed to
  `public/assets/animals/<id>-<1-5>.jpg` (128.8MB → 15.5MB). The old single-file-per-animal naming
  (`<id>.jpg`) is retired — nothing referenced it yet since Track B was never implemented. Game logic for
  the actual "random photo, collect all 5" mechanic is proposed but not yet implemented — see
  `docs/TASK_BOARD.md`.

- **2026-07-25 · chore(assets): cut the animal portrait art from 120MB to 2.9MB, moved to the correct
  folder** — Copilot's Track A output for Package 02 landed as 51 files (11 base + 40 unused
  variation-set alternates, all 1254px PNG, ~2.3MB each) in `public/assets/tutorial-park/` instead of
  the spec'd `public/assets/animals/`. Real compression testing (`duck.png`, no image content viewed —
  pure Pillow file-size measurement) showed format, not resolution, was the actual bloat: JPEG at the
  same 1254px cut file size ~8x (2549KB → 310KB) with no visible quality loss, versus resizing down which
  would have locked in a size that might not fit a still-undecided "bigger photo reveal" UI direction.
  Kept full 1254px resolution (matches the existing hero art's scale, leaves room for any future
  larger-than-icon use), converted the 11 base files to JPEG quality 85, moved them to
  `public/assets/animals/<id>.jpg`, and deleted the 40 unused variants (never referenced by any code).
  `docs/copilot-packages/02-animal-portraits.md` and `docs/TASK_BOARD.md` updated to reflect `.jpg` and
  the corrected path. Track B (wiring the images into the Journal/Camera Panel/Photo Wall/Forest screens)
  is still not implemented.

- **2026-07-25 · feat(content): added 8 new real-earth preview biomes to the Camper's route map** —
  Desert, Arctic, Coral Reef, Wetlands, Coastal, Grassland, Taiga and Volcanic Highlands join the existing
  Forest/Mountains/Lake/Safari/Rainforest as `status: 'preview'` `DestinationPreview` entries (14 total,
  none playable — same non-functional teaser pattern already established, not a Scope-boundary change).
  All 8 are `quizEligible: true` so they're available as habitat-quiz answers alongside the originals.
  Extended `DestinationId` and `saveMigration.ts`'s destination allowlist to match. Fixed a test that
  hardcoded the previous count of 6 preview cards (now 14) and extended its per-destination coverage to
  include the 8 new ids. Verified with a real-browser screenshot of the full 14-card route map. A future
  bonus Dinosaur biome (discussed but not yet added) will get `quizEligible: false`, same as Alien Planet.

- **2026-07-25 · feat(gameplay): added non-native animal reporting with a "where does it belong" habitat
  quiz** — introduces `Animal.nonNative` (a `correctHabitatId` + `impactNote`) on two new animals: the
  Red-eared Slider Turtle (Duck Pond, correct answer Lake) and the Cane Toad (Forest Trail/Fern Trail,
  correct answer Rainforest). Photographing either for the first time opens `HabitatQuiz.tsx`, a small
  accessible modal (reusing `useModalFocus`, same pattern as `CompletionCelebration`/`Journal`) asking
  the player where the animal actually belongs, with answer choices pulled from the existing
  `destinationPreviews` data. Both outcomes are equally encouraging and reveal the same fact — no fail
  state, matching the Canon's "no harsh failure" rule. The Journal gets a calm amber "Logged for the park
  rangers" note (`.invasive-note`) instead of alarm styling, and the Photo Wall summary gets a
  "Non-native sightings reported: N of M" stat. New `Animal.nonNative`-driven `reportedInvasiveSpecies`
  save field required bumping `CURRENT_SAVE_SCHEMA_VERSION` to 6 (migration updated, old saves default to
  `[]`). Verified with 8 new/updated tests plus a real-browser walkthrough (both the correct- and
  incorrect-answer branches, the Journal note, and the Photo Wall stat) — screenshots confirmed the copy
  read cleanly, catching and fixing one redundant-phrasing bug in the Cane Toad's correct-answer text
  before it shipped. Alien Planet is excluded from the quiz's answer choices via a new required
  `quizEligible` field on `DestinationPreview` (see `DECISIONS.md`'s
  `D-2026-07-25-invasive-species-quiz-eligible-flag`) rather than one-off exclusion logic, so a future
  Dinosaur biome stays excluded by default too. A second non-native animal per biome and 8 new preview
  biomes were discussed and deferred — see `docs/TASK_BOARD.md`.

- **2026-07-25 · docs(copilot-handoff): made "Claude implements Track B" the standing policy** — per
  explicit user direction, Copilot 365 is used for Track A (art) only, going forward; Track B is no
  longer offered to Copilot 365 Chat as an option even as a fallback. Updated
  `docs/copilot-packages/README.md`'s conventions and Package 02's handoff instructions to match (Package
  03 already read this way).

- **2026-07-25 · docs(copilot-handoff): drafted Package 03 — illustrated Park Map** —
  `docs/copilot-packages/03-park-map.md` specs replacing `ParkScreen.tsx`'s plain grid of location
  button-cards with a single illustrated map image and clickable location pins positioned on top of it.
  Track A is one map-illustration prompt; Track B is a new `parkMapCoordinates.ts` lookup (percentage pin
  positions, tuned against the actual art once generated), `.park-map`/`.map-pin` CSS, and replacing the
  `.location-grid` block — same underlying `goToLocation`/`visitLocation` logic, no state changes.
  Rated medium effort/risk (Package 01/02's first medium-risk package) since it touches the Park screen's
  primary navigation UI and needs care to keep pins keyboard-accessible and correctly positioned. Not yet
  implemented — tracked as a TODO on `docs/TASK_BOARD.md`.

- **2026-07-25 · docs(copilot-handoff): drafted Package 02 — animal portrait art** —
  `docs/copilot-packages/02-animal-portraits.md` specs real portrait art for all 11 animals (replacing
  emoji) across the Wildlife Journal, Camera Panel, Photo Wall summary and Forest photo buttons. Track A
  is 11 image-generation prompts sharing one master style preamble; Track B is a small new
  `animalPortraits.ts` lookup plus four small display-logic edits, preserving the Journal's existing
  no-spoiler-before-discovery behaviour. Based on Package 01's experience, the package recommends
  skipping Copilot 365 Chat for Track B and having Claude implement it directly once the images are
  back. Not yet implemented — tracked as a TODO on `docs/TASK_BOARD.md`.

- **2026-07-25 · feat(visuals): added Tutorial Park and Forest hero images, generalized the biome-visual
  pattern** — graduates the `docs/copilot-packages/01-biome-backgrounds.md` task. Copilot 365 generated
  both hero images from the package's Track A prompts (matching the established art direction); Copilot
  365 Chat could not complete Track B's code changes, so Claude implemented them directly: renamed
  `.camper-visual`/`.camper-visual-copy` to `.biome-visual`/`.biome-visual-copy` in `styles.css` (shared
  across all three biome screens now), updated `CamperScreen.tsx` to match, and added matching hero
  sections to `ParkScreen.tsx` and `ForestScreen.tsx`. Fixed one test regression along the way — the new
  Park hero's caption originally repeated the header's literal "Tutorial Park" text, breaking
  `App.test.tsx`'s `getByText('Tutorial Park')` assertion (expected exactly one match); changed the
  caption's eyebrow text to "Wildlife photography" instead. Verified visually in a real browser (both
  screens screenshotted, hero images confirmed loading) in addition to `npm run check` passing. Also
  relocated the 4 `VISUAL_DIRECTION.md` reference/mood images the user supplied from a wrongly-placed
  top-level `assets/images/` folder (not served by Vite) into `docs/design-reference/` — kept out of
  `public/` since they're reference material, not shipped assets.

- **2026-07-24 · docs(copilot-handoff): sharpened Package 01's Track A prompts against the actual
  confirmation images** — the user located and shared the 4 reference images `VISUAL_DIRECTION.md`
  describes. Confirmed `03_campervan_base_direction.png` matches the already-shipped
  `wild-camper-direction.png` exactly, and that `01_tutorial_nature_park_direction.png` is a direct,
  specific reference for the Park hero (explorer + dog companion, duck family, lizard, ivy archway
  path) — rewrote the A1 prompt to match it precisely instead of a generic landscape description.
  Confirmed `02_rainforest_many_animals_direction.png` is the separate, preview-only Rainforest
  destination and must not inform the Forest hero (A2 now explicitly excludes rainforest-only species).
  Noted the recurring explorer/dog characters are decorative art only, not a companion game mechanic —
  `AI.md`'s Scope boundary still excludes companions as gameplay. Images not yet committed to the repo
  (shared inline in chat, not as files); pending user decision on whether/how to add them.

- **2026-07-24 · docs(visual-direction): checked in `docs/VISUAL_DIRECTION.md` and reconciled it with
  Package 01** — the user supplied an existing approved art-direction doc (style, character/animal
  rules, environments, secret areas, avoid-list). Committed it as the persistent style source-of-truth,
  subordinate to `AI.md`'s Canon/Scope, with an added Scope note flagging two reconciliations: Forest
  (shipped) is not Rainforest (preview-only destination) and must not borrow its imagery, and
  Crystal Cave/Safari/Mountains/Snowlands/Beach/Wetlands are long-term direction, not current scope. The
  4 confirmation images it references aren't in the repo, so `01-biome-backgrounds.md`'s Track A prompts
  were refined to match its written style language directly rather than waiting on those images.

- **2026-07-24 · docs(copilot-handoff): added a Copilot 365 handoff package for Park/Forest biome
  background visuals** — `docs/copilot-packages/` is a new self-contained-spec workflow for outsourcing
  graphics/UI drafting to Copilot 365 (worked around its 20-file read limit and lack of zip support by
  inlining the exact code/context each package needs). Package 01 covers hero images for the Tutorial
  Park and Forest screens, matching the existing Camper screen's visual pattern and the established art
  direction (`public/assets/wild-camper/wild-camper-direction.png`). Not yet implemented — tracked as a
  TODO on `docs/TASK_BOARD.md` pending the user running it through Copilot and bringing back results.

- **2026-07-21 · fix(a11y): stop `useModalFocus` stealing focus back to the initial control on
  unrelated re-renders** — found during a post-sweep code review of `useModalFocus.ts`'s earlier
  StrictMode fix. The hook re-focused the dialog's initial control on *every* effect re-run, not just
  first mount; since `ForestScreen`/`ParkScreen` define `closeJournal` inline (a fresh function every
  render), any unrelated parent re-render while the Journal was open would snap focus back to the Close
  button, away from wherever the user had tabbed to. Fixed by gating the initial-focus move behind the
  same once-per-real-mount guard already used for the StrictMode fix. Added a regression test
  (confirmed it fails without the fix, passes with it).

- **2026-07-21 · chore(tooling): verified all 7 ported `.claude/commands` against this repo** — ran
  `add-task`, `pick-task`, `run-task`, `cold-plan-review`, `log-lesson`, `close-session`, and
  `sweep-tasks` (this session) for real. Found and fixed a real gap in `pick-task.md`: its fallback
  assumed 🔴 NOW always has a TODO, which broke once this sweep emptied it for the first time — now falls
  through to 🟠 SOON instead. Confirmed `run-task` correctly refuses to auto-decide an ambiguous
  judgment-call task via its own "stop and flag" escape hatch. `log-lesson` drafted two candidates for
  `chompy78/ai-lessons-learned` but couldn't write them - that repo isn't in this session's scope. See
  `docs/sessions/WILDLIFE_EXPLORER_SESSION_LOG_2026-07-21-sweep.md` for the full sweep narrative.
  Graduated off `docs/TASK_BOARD.md`.

- **2026-07-21 · docs: backfilled milestone-notes files for 3.2, 4.0 and 4.1** — added
  `MILESTONE_3_2_NOTES.md`, `MILESTONE_4_0_NOTES.md`, `MILESTONE_4_1_NOTES.md`, extracted from
  `docs/sessions/WILDLIFE_EXPLORER_SESSION_LOG_2026-07-20.md` and matching `MILESTONE_5_NOTES.md`'s
  terse one-paragraph-per-milestone format. Graduated off `docs/TASK_BOARD.md`.

- **2026-07-21 · test(save): covered corrupted and malformed save data** — fed `migrateSaveData`
  non-object top-levels, entirely-wrong-shaped `questProgress`/`lostPuppy`, wrong-typed array fields,
  unknown IDs mixed into valid arrays, and deeply nested garbage; confirmed it always returns a valid,
  safe `SaveData` shape. Added `saveGame.test.ts` covering `loadSave()` against unparseable JSON and
  JSON that parses but isn't an object - neither had any test before. Graduated off `docs/TASK_BOARD.md`.

- **2026-07-21 · docs: decided browser-level test tooling stays vitest + testing-library** — the
  concrete gap ("nothing proves Continue restores the right play area") is already closed by
  `src/App.test.tsx`'s jsdom-level tests. Decided against adopting Playwright as a committed
  devDependency/CI tool for now, even though it caught two real bugs as an ad hoc manual-QA aid this
  same sweep (see `D-2026-07-21-browser-test-tooling`); no new devDependency or npm script added.
  Graduated off `docs/TASK_BOARD.md`.

- **2026-07-21 · feat(ui): added a favicon** — `public/favicon.svg` (a simple 🌲 emoji glyph, matching
  the game's existing icon style) linked from `index.html`; verified it serves in both `npm run dev` and
  the production build (previously a bare browser default-favicon 404 on every load). Graduated off
  `docs/TASK_BOARD.md`.

- **2026-07-21 · ci: wired `npm run check` into GitHub Actions** — added `.github/workflows/check.yml`
  (`npm ci && npm run check` on push to `main` and on PRs); verified locally by running the same
  commands in a clean checkout. This fires `DECISIONS.md`'s `D-2026-07-21-branch-model` "CI gets added"
  revisit trigger for the no-PR-gate policy — logged as `D-2026-07-21-ci-added`, left the policy itself
  for the user to decide on. Graduated off `docs/TASK_BOARD.md`.

- **2026-07-21 · docs: normalized session-log file naming** — renamed
  `docs/sessions/SESSION_LOG_2026-07-19.md` to `WILDLIFE_EXPLORER_SESSION_LOG_2026-07-19.md` to match
  the other session logs' naming convention. Left the one historical-narrative mention of the old
  filename (in the 2026-07-20 status-review log) as-is - it accurately describes what the file was
  called at that point in time; not a broken link. Graduated off `docs/TASK_BOARD.md`.

- **2026-07-21 · chore(deps): regenerated a clean, reproducible `package-lock.json`** — a fresh
  `npm install` on the old committed lockfile produced a diff; regenerated from scratch
  (`rm -rf node_modules package-lock.json && npm install`), then confirmed `npm ci` from the new
  lockfile produces no further diff. The diff itself just reflects that `vite@8.1.5`'s own dependency
  tree has moved on upstream since the lockfile was last generated — it no longer depends on `esbuild`
  (dropping ~78 `@esbuild/<platform>` optional entries) in favor of `lightningcss`/newer `postcss` for
  its CSS pipeline; `npm run check` passes unchanged. Graduated off `docs/TASK_BOARD.md`.

- **2026-07-21 · chore: removed stale `README.md.txt`** — a leftover pre-cleanup draft from the Base64
  transfer era, confirmed unreferenced anywhere in the repo. Graduated off `docs/TASK_BOARD.md`.

- **2026-07-21 · test(app): covered New Game and Reset Save edge cases after Forest travel** —
  confirmed `createDefaultSave()` leaves no stale Forest state behind: New Game and Reset Save both land
  on a clean slate (`lastPlayArea` back to `'park'`, `forestLocation` back to `'Forest Arrival'`,
  `wildCamperUnlocked` false, no leftover photographed/discovered animals) both in the persisted save and
  by continuing play into a fresh Tutorial Park. Graduated off `docs/TASK_BOARD.md` — this was the last
  of the five 2026-07-20 NOW-section review priorities.

- **2026-07-21 · test(app): covered Forest travel and Continue restoration end-to-end** — no test
  previously exercised `App.tsx`'s `continueGame()` screen-selection logic (`forestState.test.ts` only
  covered the pure state-transition functions). Added `src/App.test.tsx`: Forest travel completing from
  the Camper, Continue restoring the Forest play area (with the correct `forestLocation`) after Forest
  travel, Continue still restoring Camper when Forest was never visited, and Continue restoring Camper
  (not Forest) after returning from Forest across a simulated reload. Graduated off `docs/TASK_BOARD.md`.

- **2026-07-21 · test(canon): confirmed non-Forest destinations remain preview-only** — audited every
  destination card (Mountains, Lake, Safari, Rainforest, Alien Planet) via Playwright; pinning any of
  them keeps the screen on the Wild Camper with no travel action rendered, only Forest travels, per
  `AI.md`'s Scope boundary. No violation found; added a regression test per destination. Also fixed a
  harmless duplicate `'forest'` union member in `GameScreen`. Graduated off `docs/TASK_BOARD.md`.

- **2026-07-21 · fix(a11y): keyboard review of Forest interactions — fixed a real `useModalFocus` bug**
  — keyboard-navigated Forest Arrival/Fern Trail via Playwright: tab order, initial dialog focus, Tab
  trap, Escape-close-and-restore. Found opening the Journal never moved focus into the dialog under
  `npm run dev`. Root cause: React StrictMode double-invokes effects in development, and the old
  cleanup's `requestAnimationFrame`-deferred focus-restore from the discarded first invocation fired
  after the real second invocation had already focused the dialog, stealing focus back. Fixed by
  capturing the pre-dialog "previous" element once per real mount and guarding the deferred restore
  with a generation counter; confirmed via Playwright this never affected production builds (no
  double-invoke there), only made dev-mode keyboard testing misleading. Added a StrictMode-wrapped
  regression test (`src/hooks/useModalFocus.test.tsx`). Screen-reader live region already matched the
  existing Park/Camper pattern, no changes needed. Graduated off `docs/TASK_BOARD.md`.

- **2026-07-21 · fix(ui): Forest layout review — Wildlife Journal panel made opaque** — reviewed Forest
  Arrival and Fern Trail at 360/390px (mobile) and 1280px (desktop) via Playwright screenshots; no
  horizontal-overflow or reflow issues found there. Found and fixed a real pre-existing bug along the
  way: `.journal-panel` inherited `.panel`'s 88%-opacity background, so opening the Journal (shared with
  the Park screen, not Forest-specific) let page content bleed through and overlap its own text. Now
  opaque. Graduated off `docs/TASK_BOARD.md`.

- **2026-07-21 · fix(deps): upgraded vitest to 4.1.10** — patched a critical `npm audit` advisory
  (GHSA-5xrq-8626-4rwp, arbitrary file read/execute when the Vitest UI server is listening).
  `npm run check` passes cleanly on the patched version; `npm audit` now reports 0 vulnerabilities.
  Graduated off `docs/TASK_BOARD.md`.

- **2026-07-20 · docs(process): confirmed commit-straight-to-`main` as the standing branch policy** —
  even for harness-pinned sessions (fast-forward-merge the pinned branch into `main` before finishing,
  no PR gate). Resolves `DECISIONS.md`'s `D-2026-07-20-web-session-branch-override` via the new
  `D-2026-07-20-branch-model-confirmed`; graduated `docs/TASK_BOARD.md`'s "Reconcile branch-model
  conflict" item off the board.

- **2026-07-20 · docs(task-board): added 21 items surfaced by a full project status review** — new
  🟠 SOON section (critical vitest audit vulnerability, stale `README.md.txt`, `package-lock.json`
  drift, session-log naming, the branch-model conflict, CI wiring, verifying the ported
  `.claude/commands`, a favicon, browser-test tooling choice, corrupted-save test coverage,
  milestone-notes backfill), itemized README's Roadmap ideas under 🟡 NEXT, and a new 🟢 SOMEDAY
  section (hosting, a privacy statement, PWA manifest, i18n, audio). See `DECISIONS.md`'s
  `D-2026-07-20-web-session-branch-override` for the branch-model conflict this review surfaced.

- **2026-07-21 · docs(tooling): ported PACT's AI-agent workflow scaffold (additive)** — `AGENTS.md`,
  `CLAUDE.md`, `.github/copilot-instructions.md`, `DECISIONS.md`, `docs/TASK_BOARD.md`, and 7 adapted
  `.claude/commands/*.md` skills, ported from `chompy78/PACT`. Unlike the same-session port to
  `chompy78/family-hub` (build-fresh), this one is additive — `AI.md` stays the real entry point
  untouched, `AGENTS.md` only adds the process layer it doesn't cover. `npm run check` (not a plain
  build) is the skills' verification command. See `DECISIONS.md`'s `D-2026-07-21-scaffold-port` and
  `D-2026-07-21-branch-model`.

- **2026-07-20 · feat: Milestone 5 — Forest arrival shell** — Forest Arrival, one short Fern Trail,
  three common animals (Forest Wren, Forest Wallaby, Shiny Forest Beetle) with photography, Wildlife
  Journal integration, return travel to the Wild Camper. Save schema version 5, migrates older saves.
  Mountains, Lake, Safari, Rainforest, and Alien Planet remain preview-only per the Canon/Scope
  boundary. Verified: TypeScript passed, 7 test files / 18 tests passed, production build passed,
  encoding audit passed.

- **2026-07-19–20 · feat: Milestone 4.1 — Wild Camper polish** — friendly destination names/icons
  (replacing raw storage IDs), first-visit Wild Camper introduction, Expedition Readiness panel, clear
  selected-state text, destination clearing, live announcements, Photo Wall discovery summary,
  responsive + reduced-motion styling. Added a reusable modal-focus hook (initial-control focus, Tab
  trapping, Escape-to-close, focus restoration) applied to Journal, Camper unlock celebration, and the
  Camper introduction. Save schema version 4 (`camperIntroductionSeen`). Added React Testing Library +
  jest-dom + jsdom test infrastructure and `scripts/check-encoding.mjs`; `npm run check` established as
  the standard verification command (typecheck + tests + build + encoding audit).

- **2026-07-19 · feat: Milestone 4.0 — Wild Camper hub** — first playable Wild Camper hub after Tutorial
  Park completion: Route Map, Field Desk, Gear Rack, and Photo Wall stations; preview cards for Forest,
  Mountains, Lake, Safari, Rainforest, Alien Planet (all explicitly preview-only); pin one destination to
  the route map. Save schema version 3 (`camperVisited`, `selectedDestination`, `lastPlayArea`); Continue
  restores the last valid play area, locked-camper states normalize back to Tutorial Park. Fixed an
  inherited double-escaped Unicode bug affecting interface icons.

- **2026-07-19 · feat: Milestone 3.2 — Tutorial Park polish and reliability** — split the growing
  `gameState.ts` into focused modules (`animalState.ts`, `locationState.ts`, `questState.ts`,
  `progressionState.ts`, `saveDefaults.ts`, `saveMigration.ts`, `stateUtils.ts`); explicit save-schema
  versioning, legacy save normalization, validation/safe defaults for malformed saves. Environmental
  clue cards for the Lost Puppy/Rare Owl/Whisper Grove progression, Wild Camper unlock celebration,
  journal keyboard focus + Escape-to-close + focus restoration, ARIA live status messages, visible
  keyboard focus styling. Tests added covering Lost Puppy, Rare Owl, Whisper Grove, Wild Camper unlock,
  and legacy/malformed save migration.

- **2026-07-19 (dated earlier) · fix: source recovery and UTF-8 encoding repair** — recovered the
  project from a Base64 source transfer after direct ZIP upload wasn't possible; normalized mojibake
  (corrupted emoji/icon characters) to UTF-8 without BOM. Packaged as the Milestone 3.1 encoding-fixed
  baseline.
