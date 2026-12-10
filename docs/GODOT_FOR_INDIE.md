# Making things in the Godot game: a guide for Indie

This is for you and your grown-up helper. You are building this game, so you decide what goes in. This guide only
shows how this project works. The animal steps in section 2 were tried on a spare copy of the project on 10 Dec 2026 (the photo steps in section 3 and the Android build were not tried).

## The big idea

The animals, habitats (biomes) and facts live in the **web game's** files. A small tool copies them into the Godot
game. So you change the data in one place, run one command, and both games see it.

| What | Where it lives |
|---|---|
| Animals (name, emoji, habitat, fun fact) | `src/data/animals.ts` |
| Biomes and their animals | `src/data/biomes.ts` |
| Animal facts (5 per animal with photos) | `src/data/animalFacts.ts` |
| How many photos each animal has | `src/data/animalPhotoVariants.ts` |
| Copy for Godot (made by a command, do not edit) | `godot/data/game_data.json` |
| Game code in Godot | `godot/scripts/`, `godot/autoload/` |
| Photos | `public/assets/animals/` |

## 1. Run the game

In a terminal, in the project folder:

```
godot4 --path godot
```

(`godot4` is at `~/.local/bin/godot4`.) The first time, run the photo step in section 3, or animals show as emoji.

## 2. Add a new animal with just an emoji

1. Open `src/data/animals.ts`. Copy a whole animal block (for example the `loon` one, which lives in a biome) and paste it just under itself.
2. Change `id` (lowercase, dashes, like `snow-fox`), `name`, `habitat`, `funFact`, `emoji` and the hint.
3. Open `src/types/Ids.ts` and add the same id to the `AnimalId` list. (Checked: without this, `npx tsc --noEmit` shows "not assignable to type AnimalId" errors.)
4. Open `src/data/biomes.ts` and add the id to one `animalIds` list inside the biome where it lives. Each section currently has exactly two animals.
5. Run the data copy: `npm run godot:data`
6. Run the game (section 1) and visit that biome.

An animal with no photos shows its emoji and gives no photo collecting. That is fine. Ask your helper before adding a
third animal to a section. It is allowed, but the tests expect two per section and six per biome, so `npm run check` and
`npm run check:godot` will say "has 2 animals" failed until your helper changes those tests. (Checked by adding a
third animal to Mountains / Alpine Meadow.) To keep every check green, swap an animal instead of adding one.

## 3. Add photos for an animal

1. Put five pictures in `public/assets/animals/` named `snow-fox-1.jpg` to `snow-fox-5.jpg`.
2. In `src/data/animalPhotoVariants.ts` add `'snow-fox': 5` to the list.
3. In `src/data/animalFacts.ts` add exactly 5 facts for it (fact 1 goes with photo 1, and so on).
4. Run `npm run godot:data`, then `bash scripts/sync-godot-assets.sh`.

The sync script copies pictures into `godot/assets` as `.dat` files. That folder is not saved in git on purpose
(`godot/.gitignore`), so run the script again on any new computer.

## 4. Check your work

```
npm run check:godot
```

This runs the Godot tests and opens every screen once. It needs the Godot program. It passes when it shows
`0 failed` and no `SCRIPT ERROR`. For the web side, `npm run check` should also pass.

## 5. Build the Android app

```
bash scripts/build-godot-android.sh
```

The app file appears in `godot/build/android/WildlifeExplorer.apk`. It needs Godot's Android export templates and the
Android tools already set up (your helper can check). Share it by Taildrop only; the Godot game is private for now.

## 6. What NOT to do

These rules are the game's Canon (in `AI.md`) and apply to Godot too:

- No combat and no harsh failure. Wrong answers are gentle.
- Never catch, collect, harm or kill an animal. You collect photos, never animals.
- The Lost Puppy is helped and reunited, never collected.
- Do not add shops, crafting, inventory, companions or money without asking John first.
- Do not edit `godot/data/game_data.json` by hand; it is overwritten by `npm run godot:data`.
- Do not put the game online or share a public link until John says so.

## Tips

- Change one small thing, run the game, then run the check.
- Some rules are written twice (TypeScript and GDScript: `game_logic.gd`, `shot_rating.gd`, `mini_logic.gd`). If you change a rule, change both.
- Stuck? Show your helper the error message.
