# Web game review, 10 December 2026

Fixed (each with a test in `src/state/saveStorageFailure.test.ts`):
- `loadSave`, `saveGame` and `clearSave` threw when localStorage was disabled or full, which would crash the app. They now fail quietly.
- `migrateSaveData` kept duplicate ids in animal and location lists, which could inflate counts. It now de-duplicates.

Judgement calls (not changed, content is Indie's):
- Canon wording: tips in `src/data/animals.ts` say "Catch the Butterfly", "Capture the Lost Puppy", "Catch the Dragonfly", "catch it mid-watch" (Meerkat). These mean photographing, but "catch/capture" could read as collecting. Suggest "Photograph ... when".
- Role text "bonus 6th photo to collect" and "Collection Book" refer to photos, so they look fine.
- Migration does not re-run the tutorial check, so a save with the puppy quest done, Whisper Grove found and owl photographed but `wildCamperUnlocked` false stays locked until another photo is taken. Unlikely in practice.
- Migration does not enforce quest flag order (for example `completed` true with `foundPuppy` false). Harmless today.
