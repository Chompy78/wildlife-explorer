import { afterEach, describe, expect, it, vi } from 'vitest';
import { clearSave, createDefaultSave, loadSave, saveGame } from './saveGame';
import { migrateSaveData } from './saveMigration';

describe('localStorage failures must never crash the game', () => {
  afterEach(() => vi.restoreAllMocks());

  it('loadSave returns a default save when reading storage throws (storage disabled)', () => {
    vi.spyOn(Storage.prototype, 'getItem').mockImplementation(() => { throw new Error('SecurityError'); });
    expect(loadSave()).toEqual(createDefaultSave());
  });

  it('saveGame does not throw when storage is full or disabled', () => {
    vi.spyOn(Storage.prototype, 'setItem').mockImplementation(() => { throw new DOMException('full', 'QuotaExceededError'); });
    expect(() => saveGame(createDefaultSave())).not.toThrow();
  });

  it('clearSave does not throw when storage is disabled', () => {
    vi.spyOn(Storage.prototype, 'removeItem').mockImplementation(() => { throw new Error('SecurityError'); });
    expect(() => clearSave()).not.toThrow();
  });
});

describe('migrateSaveData duplicates', () => {
  it('removes duplicate ids so counts of animals and photos are not inflated', () => {
    const save = migrateSaveData({
      discoveredAnimals: ['duck', 'duck'],
      photographedAnimals: ['duck', 'duck'],
      discoveredLocations: ['Duck Pond', 'Duck Pond'],
    });
    expect(save.discoveredAnimals).toEqual(['duck']);
    expect(save.photographedAnimals).toEqual(['duck']);
    expect(save.discoveredLocations).toEqual(['Duck Pond']);
  });
});
