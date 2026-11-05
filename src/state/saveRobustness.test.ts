import { beforeEach, describe, expect, it } from 'vitest';
import { animals } from '../data/animals';
import { biomes, getBiomeAnimalIds } from '../data/biomes';
import { CURRENT_SAVE_SCHEMA_VERSION } from '../types/SaveData';
import { createDefaultSave, loadSave, migrateSaveData, SAVE_KEY } from './saveGame';

const defaults = createDefaultSave();

function expectValidSave(save: ReturnType<typeof migrateSaveData>) {
  expect(save.schemaVersion).toBe(CURRENT_SAVE_SCHEMA_VERSION);
  expect(Array.isArray(save.discoveredAnimals)).toBe(true);
  expect(Array.isArray(save.photographedAnimals)).toBe(true);
  expect(save.discoveredLocations.length).toBeGreaterThan(0);
  for (const biome of biomes) {
    expect(biome.locations.map((l) => l.name)).toContain(save[biome.saveKey]);
  }
}

describe('migrateSaveData robustness', () => {
  it.each([
    ['null', null], ['undefined', undefined], ['array', []], ['string', 'x'], ['number', 42], ['empty object', {}],
  ])('handles %s without throwing and returns defaults', (_n, input) => {
    const save = migrateSaveData(input);
    expectValidSave(save);
    expect(save).toEqual(defaults);
  });

  it('survives wrong field types', () => {
    const save = migrateSaveData({
      selectedRole: 5, discoveredAnimals: 'duck', photographedAnimals: { a: 1 }, discoveredLocations: 'Duck Pond',
      currentLocation: 7, questProgress: 'nope', photographCounts: [1, 2], achievements: 3, collectedPhotoVariants: null,
      reportedInvasiveSpecies: true, forestLocation: 1, lastPlayArea: {}, wildCamperUnlocked: 'yes',
    });
    expectValidSave(save);
    expect(save.discoveredAnimals).toEqual([]);
    expect(save.selectedRole).toBeNull();
    expect(save.discoveredLocations).toEqual(['Park Entrance']);
    expect(save.photographCounts).toEqual({});
    expect(save.currentLocation).toBe('Park Entrance');
  });

  it('drops unknown locations, animals and non-string entries', () => {
    const save = migrateSaveData({
      currentLocation: 'Atlantis', discoveredLocations: ['Atlantis', 'Duck Pond', 5, null],
      discoveredAnimals: ['not-an-animal', 1, null, animals[0].id],
      photographCounts: { [animals[0].id]: -3, bogus: 4 },
    });
    expect(save.currentLocation).toBe('Park Entrance');
    expect(save.discoveredLocations).toEqual(['Duck Pond']);
    expect(save.discoveredAnimals).toEqual([animals[0].id]);
    expect(save.photographCounts).toEqual({});
  });

  it('normalises a future schema version to the current one', () => {
    const save = migrateSaveData({ schemaVersion: 9999, selectedRole: 'photographer', unknownNewField: { a: 1 } });
    expectValidSave(save);
    expect(save.selectedRole).toBe('photographer');
    expect(save).not.toHaveProperty('unknownNewField');
  });

  it('fills missing or invalid per-biome location fields with the biome default', () => {
    const input: Record<string, unknown> = { [biomes[0].saveKey]: 'Nowhere', [biomes[1].saveKey]: 12 };
    const save = migrateSaveData(input);
    for (const biome of biomes) expect(save[biome.saveKey]).toBe(biome.locations[0].name);
  });

  it('keeps valid per-biome locations', () => {
    const biome = biomes.find((b) => b.locations.length > 1)!;
    const save = migrateSaveData({ [biome.saveKey]: biome.locations[1].name });
    expect(save[biome.saveKey]).toBe(biome.locations[1].name);
  });

  it('handles very large arrays and keeps only known entries', () => {
    const big = Array.from({ length: 200_000 }, (_, i) => (i % 2 ? animals[0].id : `junk-${i}`));
    const save = migrateSaveData({ discoveredAnimals: big, photographedAnimals: big, achievements: big });
    expectValidSave(save);
    expect(save.discoveredAnimals.every((id) => id === animals[0].id)).toBe(true);
  });
});

describe('loadSave with odd stored payloads', () => {
  beforeEach(() => localStorage.clear());

  it.each([['null', 'null'], ['array', '[]'], ['empty object', '{}'], ['corrupt', '{"a":'], ['empty string', ''], ['number', '7']])(
    'returns a valid default save for %s', (_n, raw) => {
      localStorage.setItem(SAVE_KEY, raw);
      let save!: ReturnType<typeof loadSave>;
      expect(() => { save = loadSave(); }).not.toThrow();
      expectValidSave(save);
      expect(save).toEqual(defaults);
    });
});

describe('biome registry defaults', () => {
  it('every biome has a non-empty default location with animals', () => {
    for (const biome of biomes) {
      expect(biome.locations.length, biome.id).toBeGreaterThan(0);
      expect(biome.locations[0].name, biome.id).toBeTruthy();
      expect(defaults[biome.saveKey]).toBe(biome.locations[0].name);
      expect(biome.locations[0].animalIds.length, biome.id).toBeGreaterThan(0);
    }
  });

  it('animal ids are unique within animals.ts and across biomes', () => {
    const ids = animals.map((a) => a.id);
    expect(new Set(ids).size).toBe(ids.length);
    const biomeIds = biomes.flatMap(getBiomeAnimalIds);
    expect(new Set(biomeIds).size).toBe(biomeIds.length);
    for (const id of biomeIds) expect(ids).toContain(id);
  });
});
