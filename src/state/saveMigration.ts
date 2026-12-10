import { defaultLostPuppyQuestProgress } from './saveDefaults';
import { animals } from '../data/animals';
import { validAchievementIds } from '../data/achievements';
import { ALL_PHOTO_VARIANT_KEYS } from '../data/animalPhotoVariants';
import { biomes, isBiomeId } from '../data/biomes';
import type { BiomeLocationKey } from '../types/Biome';
import { CURRENT_SAVE_SCHEMA_VERSION, type PlayArea, type SaveData } from '../types/SaveData';
import type { AnimalId, LocationName } from '../types/Ids';
import type { DestinationId } from '../types/Destination';

const validLocations: LocationName[] = ['Park Entrance', 'Duck Pond', 'Open Meadow', 'Forest Trail', 'Strange Old Tree', 'Whisper Grove'];
// Every animal in animals.ts is a valid id, so a new animal (or biome) needs no edit here.
const validAnimals: AnimalId[] = animals.map((animal) => animal.id);
const validDestinations: DestinationId[] = ['forest', 'mountains', 'lake', 'safari', 'rainforest', 'alien-planet', 'desert', 'arctic', 'coral-reef', 'wetlands', 'coastal', 'grassland', 'taiga', 'volcanic-highlands'];

export function migrateSaveData(input: unknown): SaveData {
  const parsed = isRecord(input) ? input : {};
  const questProgress = isRecord(parsed.questProgress) ? parsed.questProgress : {};
  const lostPuppy = isRecord(questProgress.lostPuppy) ? questProgress.lostPuppy : {};
  const currentLocation = validLocations.includes(parsed.currentLocation as LocationName) ? parsed.currentLocation as LocationName : 'Park Entrance';
  const wildCamperUnlocked = Boolean(parsed.wildCamperUnlocked);
  const selectedDestination = wildCamperUnlocked && validDestinations.includes(parsed.selectedDestination as DestinationId)
    ? parsed.selectedDestination as DestinationId : null;
  const requestedArea = parsed.lastPlayArea as PlayArea;

  return {
    schemaVersion: CURRENT_SAVE_SCHEMA_VERSION,
    selectedRole: typeof parsed.selectedRole === 'string' ? parsed.selectedRole : null,
    discoveredAnimals: filterKnown(parsed.discoveredAnimals, validAnimals),
    photographedAnimals: filterKnown(parsed.photographedAnimals, validAnimals),
    discoveredLocations: withParkEntrance(filterKnown(parsed.discoveredLocations, validLocations)),
    currentLocation,
    questProgress: { lostPuppy: {
      ...defaultLostPuppyQuestProgress,
      started: Boolean(lostPuppy.started), foundPawprints: Boolean(lostPuppy.foundPawprints),
      foundToy: Boolean(lostPuppy.foundToy), foundPuppy: Boolean(lostPuppy.foundPuppy), completed: Boolean(lostPuppy.completed),
    } },
    rareOwlSpotted: Boolean(parsed.rareOwlSpotted),
    whisperGroveDiscovered: Boolean(parsed.whisperGroveDiscovered),
    wildCamperUnlocked,
    camperVisited: wildCamperUnlocked && Boolean(parsed.camperVisited),
    camperIntroductionSeen: wildCamperUnlocked && Boolean(parsed.camperIntroductionSeen),
    selectedDestination,
    lastPlayArea: wildCamperUnlocked && (requestedArea === 'forest' || requestedArea === 'camper' || isBiomeId(requestedArea)) ? requestedArea : 'park',
    forestLocation: parsed.forestLocation === 'Fern Trail' ? 'Fern Trail' : 'Forest Arrival',
    ...migrateBiomeLocations(parsed),
    reportedInvasiveSpecies: filterKnown(parsed.reportedInvasiveSpecies, validAnimals),
    collectedPhotoVariants: filterKnown(parsed.collectedPhotoVariants, ALL_PHOTO_VARIANT_KEYS),
    photographCounts: migratePhotographCounts(parsed.photographCounts, validAnimals),
    achievements: filterKnown(parsed.achievements, validAchievementIds),
  };
}

// Keeps each biome's remembered section only if it is a real section of that biome.
function migrateBiomeLocations(parsed: Record<string, unknown>): Pick<SaveData, BiomeLocationKey> {
  return Object.fromEntries(biomes.map((biome) => {
    const saved = parsed[biome.saveKey];
    return [biome.saveKey, biome.locations.some((location) => location.name === saved) ? saved : biome.locations[0].name];
  })) as Pick<SaveData, BiomeLocationKey>;
}
function isRecord(value: unknown): value is Record<string, unknown> { return typeof value === 'object' && value !== null; }
function withParkEntrance(locations: LocationName[]): LocationName[] { return locations.length ? locations : ['Park Entrance']; }
function filterKnown<T extends string>(value: unknown, allowed: readonly T[]): T[] {
  return Array.isArray(value) ? [...new Set(value.filter((item): item is T => typeof item === 'string' && allowed.includes(item as T)))] : [];
}
function migratePhotographCounts(value: unknown, allowed: readonly AnimalId[]): Partial<Record<AnimalId, number>> {
  if (!isRecord(value)) return {};
  const result: Partial<Record<AnimalId, number>> = {};
  for (const id of allowed) {
    const count = value[id];
    if (typeof count === 'number' && Number.isFinite(count) && count > 0) result[id] = Math.floor(count);
  }
  return result;
}
