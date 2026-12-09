// Guards against the web game and the Godot port drifting apart (the rules are written twice).
import { describe, expect, it } from 'vitest';
import gameDataRaw from '../../godot/data/game_data.json?raw';
import gameLogic from '../../godot/scripts/game_logic.gd?raw';
import { animals } from '../data/animals';
import { biomes } from '../data/biomes';
import { roles } from '../data/roles';
import { CURRENT_SAVE_SCHEMA_VERSION } from '../types/SaveData';

const gameData = JSON.parse(gameDataRaw);

describe('Godot port stays in step with the web game', () => {
  it('uses the same save schema version', () => {
    const match = gameLogic.match(/const SCHEMA_VERSION\s*:?=\s*(\d+)/);
    expect(match).not.toBeNull();
    expect(Number(match![1])).toBe(CURRENT_SAVE_SCHEMA_VERSION);
  });
  it('has exported data that matches the web data (run npm run godot:data if this fails)', () => {
    expect(gameData.animals.map((a: { id: string }) => a.id)).toEqual(animals.map((a) => a.id));
    expect(gameData.biomes.map((b: { id: string }) => b.id)).toEqual(biomes.map((b) => b.id));
    expect(gameData.roles.map((r: { id: string }) => r.id)).toEqual(roles.map((r) => r.id));
  });
});
