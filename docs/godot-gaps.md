# Web version vs Godot version: gap list

Written 9 Dec 2026 by an AI helper, from reading the code. Checked again 10 Dec against the code, and the Add-an-animal steps were run on a copy. This is a list, not a plan: what to
port, and in what order, is Indie's and John's choice. Anything still not confirmed is marked [VERIFY].

Key: **Both** = in web and Godot. **Web only** = missing from Godot. **Godot only** = missing from web.

## Table

| Feature | Status | Where it shows |
|---|---|---|
| Start screen, New/Continue | Both | `src/components/StartScreen.tsx`; `godot/scripts/start_screen.gd` |
| Role choice (6 roles) and role bonuses | Both | `src/data/roles.ts`, `roleBonuses.ts`; `godot/scripts/role_screen.gd`, `game_logic.gd` (unlocks_bonus_facts) |
| Tutorial Park and 6-pin park map | Both | `src/components/ParkScreen.tsx`, `src/data/parkMapCoordinates.ts`; `godot/scripts/park_screen.gd` |
| Lost Puppy quest | Both | `src/data/quests.ts`, `QuestPanel.tsx`; `godot/scripts/park_screen.gd`, `game_logic.gd` |
| Location clues | Both | `src/components/LocationClues.tsx`; `park_screen.gd` (clue button) |
| Rare Owl, Whisper Grove, Wild Camper unlock | Both | `src/state/progressionState.ts`; `godot/scripts/game_logic.gd` |
| Wild Camper, stations, Photo Wall, Journey Planner | Both | `CamperScreen.tsx`, `PhotoWallSummary.tsx`; `godot/scripts/camper_screen.gd` |
| Expedition Readiness card (3-item checklist on the Camper screen) | Web only | `ExpeditionReadiness.tsx`; no matching card in `godot/scripts/camper_screen.gd` (checked: grep for readiness/expedition finds only the Field Desk text). Godot has the Journey Planner instead |
| Forest and Fern Trail | Both | `ForestScreen.tsx`, `src/state/forestState.ts`; `forest_screen.gd` |
| 13 other biomes (Lake to Alien Planet) | Both | `src/data/biomes.ts`; one generic `godot/scripts/biome_screen.gd` reading `game_data.json` |
| Photo camera, shutter, difficulty | Both | `CameraPanel.tsx`; `godot/scripts/camera_panel.gd` |
| Camera zoom, mood, "Great shot" streaks, golden pulse | Both | `src/data/shotRating.ts`; `godot/scripts/shot_rating.gd`, `focus_track.gd` |
| Photo quality sharpening | Both | `src/data/photoQuality.ts`; Godot does it in `overlays.gd` (`show_quality`, `shaders/blur.gdshader`: a miss is blurry, a Great Shot is crisp) |
| New-photo reveal and "Did you know?" facts | Both | `PhotoReveal.tsx`, `animalFacts.ts`; `godot/scripts/overlays.gd` |
| Wildlife Journal by biome | Both | `Journal.tsx`; `overlays.gd` |
| Photo album (grid, locked slots) | Both | `PhotoAlbum.tsx`; `overlays.gd` |
| Habitat quiz (non-native animals) | Both | `HabitatQuiz.tsx`; `overlays.gd`, `game_logic.gd` |
| Biome-completion quiz and "Tutorial Park Ranger" | Both | `BiomeQuiz.tsx`, `src/data/achievements.ts`; `overlays.gd`, `autoload/data.gd` |
| Completion celebration | Both | `CompletionCelebration.tsx`; `Overlays.celebration` in `overlays.gd`, called from `park_screen.gd` |
| Mini games (7: memory, who, habitat, time, find, count, pattern) | Both | `src/data/miniGames.ts`, `MiniGames.tsx`; `godot/scripts/mini_logic.gd`, `minigames_screen.gd` |
| Sound effects | Both | `src/audio/sound.ts`; `godot/autoload/sfx.gd` |
| Habitat ambient sound and mute | Both | `src/hooks/useAmbient.ts`, `SoundToggle.tsx`; `sfx.gd`, `sound_toggle.gd` |
| Save schema version 15 | Both (same number) | `src/types/SaveData.ts`; `godot/scripts/game_logic.gd` (SCHEMA_VERSION) |
| Save storage and migration | Both, different code | `src/state/saveMigration.ts` (browser storage); `godot/autoload/save.gd` + `GameLogic.migrate` (file in user://). Rules are copied by hand, so they can drift: **Risk: medium** |
| Reduced motion | Both (partly) | `src/styles.css` (all animations); Godot only checks it in `camera_panel.gd` [VERIFY other screens] |
| Keyboard use and focus handling | Web stronger | `src/hooks/useModalFocus.ts`, aria labels throughout; Godot buttons are focusable (`ui.gd` FOCUS_ALL) but no modal focus trap or screen-reader labels found [VERIFY] |
| Screen reader labels (aria) | Web only | `src/components/*.tsx`; none in `godot/` |
| Phone and tablet layout | Both | `src/styles.css`; `godot/tests/shots_phone.gd` |
| Public website (GitHub Pages) | Web only | `.github/workflows/deploy.yml`. Godot is private (`D-2026-11-29-godot-private-for-now`) |
| PWA / offline install | Neither | No manifest or service worker in `public/` or `index.html` (checked: `ls public`, grep) |
| Android app (APK) | Godot only | `scripts/build-godot-android.sh`, `godot/export_presets.cfg` |
| Windows and Godot web exports | Godot only | `scripts/build-godot-windows.sh`, `build-godot-web.sh` |
| Art: animal photos | Both, same files | 17 animals x 5 photos in `public/assets/animals`, copied to `godot/assets` by `scripts/sync-godot-assets.sh` (85 files each) |
| Art per biome | Both | Tutorial Park, Forest, Wild Camper have backdrop art (`public/assets/{tutorial-park,forest,wild-camper}`). Lake folder is empty. Other 11 biomes have no art: animals show as emoji. Same in both |
| Animals with photos | 17 of 93 | Lake animals have photos; the other biome animals are emoji only (`src/data/animalPhotoVariants.ts`, `photoCounts` in `game_data.json`) |
| Tests | Both, different kinds | Web: 27 `*.test.ts(x)` files under `src/` (state, data, components, save migration, robustness). Godot: `godot/tests/run_tests.gd` (66 checks), `smoke.gd` (opens every screen), `monkey.gd`, `taps.gd`, shots |
| Component/screen tests | Web only | `src/components/*.component.test.tsx`; Godot has only the smoke test |
| Data source | Web owns it | `src/data/*.ts` exported by `npm run godot:data` to `godot/data/game_data.json` |

## Biggest gaps, ranked for "ending up as a Godot game"

1. **Two copies of the rules.** Save migration, shot rating, mini games and role bonuses are written twice (TypeScript and GDScript), so a change can break one side. Biggest long-term risk.
2. **Data still lives in the web code.** Adding an animal means editing `src/data/*.ts` and running `npm run godot:data`. The Godot game cannot stand alone until the data moves.
3. **Godot cannot be shared.** It is private for now (Taildrop only). 11 of 13 biomes and 76 of 93 animals have no art, so most of the game looks like emoji.
4. **Accessibility is thinner in Godot.** Reduced motion is checked in one screen; no screen-reader labels or modal focus handling found [VERIFY].
5. **Fewer tests in Godot.** 66 checks and a smoke test, no per-screen tests, and `check:godot` is not part of `npm run check`.

Note: `AI.md` still says "Save schema version 9"; the code says 15. AI.md is out of date on that line.
