// Writes godot/data/parity_fixtures.json: inputs and the TypeScript implementation's outputs, so the Godot
// test (godot/tests/parity.tscn) can check the GDScript copy of each rule gives the same answers.
// Deterministic (no Math.random). Run: npx -y vite-node scripts/export-parity-fixtures.ts
import { writeFileSync } from 'node:fs';
import { animals } from '../src/data/animals';
import { roles } from '../src/data/roles';
import { biomes } from '../src/data/biomes';
import { clearTimeOfDay, gameAnimals, maskName, buildCountRound, extendPattern } from '../src/data/miniGames';
import { nextStreak, rateShot, shotMessage, shotPoints, ZOOM_LEVELS, ZOOMS, type ShotRating } from '../src/data/shotRating';
import { effectivePhotoDifficulty, getsBonusFirstPhotoFact, getsBonusPhotoSlot, seesLockedLocationPreview, unlocksBonusFacts } from '../src/data/roleBonuses';
import { migrateSaveData } from '../src/state/saveMigration';

// --- shot rating ---
const widths = new Set<number>([0, 0.05, 0.1, 0.16, 0.28, 0.42, 1]);
for (const z of ZOOM_LEVELS) for (const w of [0.16, 0.28, 0.42]) widths.add(w * ZOOMS[z].width);
const shotRate: unknown[] = [];
for (const w of widths) {
  const positions = new Set<number>([0, 0.25, 0.5, 0.75, 1, -0.2, 1.3]);
  for (let i = 0; i <= 20; i += 1) positions.add(i / 20);
  for (const d of [w * 0.1, w * 0.5, w * 0.1 + 1e-9, w * 0.5 + 1e-9, w * 0.1 - 1e-9, w * 0.5 - 1e-9]) { positions.add(0.5 + d); positions.add(0.5 - d); }
  for (const p of positions) shotRate.push({ position: p, width: w, expected: rateShot(p, w) });
}
const ratings: ShotRating[] = ['nice', 'great', 'perfect'];
const shotStreak: unknown[] = [];
const shotMsg: unknown[] = [];
for (const r of ratings) for (const s of [0, 1, 2, 3, 10]) {
  shotStreak.push({ streak: s, rating: r, expected: nextStreak(s, r) });
  shotMsg.push({ rating: r, streak: s, expected: shotMessage(r, s) });
}
const shotPts: unknown[] = [];
for (const r of ratings) for (const z of ZOOM_LEVELS) shotPts.push({ rating: r, zoom: z, expected: shotPoints(r, z) });

// --- role bonuses ---
const roleIds: (string | null)[] = [...roles.map((r) => r.id), null, 'not-a-role', ''];
const roleBonus: unknown[] = [];
for (const role of roleIds) for (const a of animals) {
  roleBonus.push({
    role, animalId: a.id,
    bonusFacts: unlocksBonusFacts(role, a), difficulty: effectivePhotoDifficulty(role, a),
  });
}
const roleFlags = roleIds.map((role) => ({ role, firstPhotoFact: getsBonusFirstPhotoFact(role), lockedPreview: seesLockedLocationPreview(role), photoSlot: getsBonusPhotoSlot(role) }));

// --- mini games (deterministic parts) ---
const names = ['Heron', 'Great Blue Heron', 'Ox', 'Fox', 'Red Fox', 'A.B (c)', 'Bass', 'Mr. Owl+'];
const maskCases: unknown[] = [];
for (const a of animals) maskCases.push({ text: a.funFact, name: a.name, expected: maskName(a.funFact, a.name) });
const texts = ['The Heron herons. Herons eat. A great blue heron stands.', 'foxes and Fox and FOXES', 'Mr. Owl+ hoots; mr. owl+s too', 'Bass bass basses', 'no match here', '', 'Ox oxes ox'];
for (const t of texts) for (const n of names) maskCases.push({ text: t, name: n, expected: maskName(t, n) });
const activeStrings = ['Day', 'Daytime', 'Morning and late afternoon', 'Evening', 'Dusk and dawn', 'Night', 'Night and day', 'Dawn', 'Dusk and night', 'Morning and evening', 'Nocturnal', 'Crepuscular', 'Midday', 'Always', 'AFTERNOON', 'Twilight', ''];
const timeCases: unknown[] = [];
for (const a of animals) timeCases.push({ activeTime: a.activeTime, expected: clearTimeOfDay(a) });
for (const s of activeStrings) timeCases.push({ activeTime: s, expected: clearTimeOfDay({ activeTime: s }) });
const gameAnimalIds = gameAnimals().map((a) => a.id);
// Count round: drive the TS rng so each answer 2..6 occurs, record the choices. (Godot checks its own rounds
// against this table: for each answer, choices must match.)
const countChoices: Record<string, number[]> = {};
for (let target = 0; target < 5; target += 1) {
  const seq: number[] = [];
  const rng = () => { seq.push(0); return (target + 0.5) / 5 - 0.01; };
  const round = buildCountRound(rng);
  countChoices[String(round.answer)] = round.choices;
}
const patternCases = [0, 0.3, 0.99].map((v) => ({ sequence: [1, 2], padSize: 4, rngValue: v, expected: extendPattern([1, 2], 4, () => v) }));

// --- save migration ---
const allAnimalIds = animals.map((a) => a.id);
const biome0 = biomes[0];
const saves: { name: string; input: unknown }[] = [
  { name: 'empty object', input: {} }, { name: 'null', input: null }, { name: 'string', input: 'junk' }, { name: 'number', input: 42 }, { name: 'array', input: [1, 2] },
  { name: 'v1 minimal', input: { schemaVersion: 1, discoveredAnimals: ['duck'], currentLocation: 'Duck Pond' } },
  { name: 'v3 role and quest', input: { schemaVersion: 3, selectedRole: 'zoologist', discoveredAnimals: [allAnimalIds[0]], questProgress: { lostPuppy: { started: true, foundPawprints: true } } } },
  { name: 'v9 camper', input: { schemaVersion: 9, wildCamperUnlocked: true, camperVisited: true, camperIntroductionSeen: true, selectedDestination: 'lake', lastPlayArea: 'camper' } },
  { name: 'unknown animals dropped', input: { discoveredAnimals: ['nope', allAnimalIds[0], 7, null], photographedAnimals: 'not-array' } },
  { name: 'duplicate animals', input: { discoveredAnimals: [allAnimalIds[0], allAnimalIds[0], allAnimalIds[1]], reportedInvasiveSpecies: [allAnimalIds[2], allAnimalIds[2]] } },
  { name: 'duplicate locations', input: { discoveredLocations: ['Duck Pond', 'Duck Pond', 'Open Meadow'] } },
  { name: 'empty locations', input: { discoveredLocations: [] } },
  { name: 'bad locations', input: { discoveredLocations: ['Moon'], currentLocation: 'Moon' } },
  { name: 'locked camper strips fields', input: { wildCamperUnlocked: false, camperVisited: true, camperIntroductionSeen: true, selectedDestination: 'lake', lastPlayArea: 'forest' } },
  { name: 'unlocked bad destination', input: { wildCamperUnlocked: true, selectedDestination: 'narnia', lastPlayArea: 'narnia' } },
  { name: 'unlocked each destination', input: { wildCamperUnlocked: true, selectedDestination: 'volcanic-highlands', lastPlayArea: 'volcanic-highlands' } },
  { name: 'unlocked forest area', input: { wildCamperUnlocked: true, lastPlayArea: 'forest', forestLocation: 'Fern Trail' } },
  { name: 'bad forest location', input: { forestLocation: 'Nowhere' } },
  { name: 'quest not object', input: { questProgress: 'x' } },
  { name: 'quest lostPuppy not object', input: { questProgress: { lostPuppy: 5 } } },
  { name: 'quest truthy values', input: { questProgress: { lostPuppy: { started: 1, foundPawprints: 'yes', foundToy: 0, foundPuppy: '', completed: true } } } },
  { name: 'quest array', input: { questProgress: { lostPuppy: [true] } } },
  { name: 'truthy flags', input: { rareOwlSpotted: 1, whisperGroveDiscovered: 'x', wildCamperUnlocked: 1 } },
  { name: 'falsy flags', input: { rareOwlSpotted: 0, whisperGroveDiscovered: '', wildCamperUnlocked: null } },
  { name: 'role non string', input: { selectedRole: 5 } }, { name: 'role empty string', input: { selectedRole: '' } }, { name: 'role unknown string', input: { selectedRole: 'wizard' } },
  { name: 'counts mixed', input: { photographCounts: { [allAnimalIds[0]]: 2.7, [allAnimalIds[1]]: 0, [allAnimalIds[2]]: -3, [allAnimalIds[3]]: '4', [allAnimalIds[4]]: 1e9, nope: 5, [allAnimalIds[5]]: 0.5 } } },
  { name: 'counts not object', input: { photographCounts: 5 } },
  { name: 'counts array', input: { photographCounts: [1, 2] } },
  { name: 'achievements bad', input: { achievements: ['nope', 3, 'tutorial-park-ranger'] } },
  { name: 'photo variants', input: { collectedPhotoVariants: [`${allAnimalIds[0]}-1`, `${allAnimalIds[0]}-99`, 'x', `${allAnimalIds[0]}-1`] } },
  { name: 'biome location valid', input: { [biome0.saveKey]: biome0.locations[biome0.locations.length - 1].name } },
  { name: 'biome location invalid', input: { [biome0.saveKey]: 'Nowhere' } },
  { name: 'unlocked each biome area', input: { wildCamperUnlocked: true, lastPlayArea: biomes[biomes.length - 1].id } },
  { name: 'full v15 save', input: { schemaVersion: 15, selectedRole: 'explorer', discoveredAnimals: allAnimalIds.slice(0, 5), photographedAnimals: allAnimalIds.slice(0, 3), discoveredLocations: ['Park Entrance', 'Duck Pond'], currentLocation: 'Duck Pond', rareOwlSpotted: true, wildCamperUnlocked: true, camperVisited: true, photographCounts: { [allAnimalIds[0]]: 3 } } },
  { name: 'future schema version', input: { schemaVersion: 99, selectedRole: 'zoologist' } },
];
for (const b of biomes) saves.push({ name: `biome ${b.id} last location`, input: { [b.saveKey]: b.locations[b.locations.length - 1].name, wildCamperUnlocked: true, lastPlayArea: b.id } });
const saveMigration = saves.map((s) => ({ name: s.name, input: s.input, expected: migrateSaveData(s.input) }));

const fixtures = {
  note: 'Generated by scripts/export-parity-fixtures.ts from the TypeScript rules. Do not edit by hand.',
  shotRate, shotStreak, shotMsg, shotPts, roleBonus, roleFlags, maskCases, timeCases, gameAnimalIds, countChoices, patternCases, saveMigration,
};
writeFileSync(new URL('../godot/data/parity_fixtures.json', import.meta.url), JSON.stringify(fixtures, null, 1) + '\n');
const total = [shotRate, shotStreak, shotMsg, shotPts, roleBonus, roleFlags, maskCases, timeCases, patternCases, saveMigration].reduce((n, a) => n + a.length, 0) + 1 + Object.keys(countChoices).length;
console.log(`parity fixtures: ${total} cases written`);
