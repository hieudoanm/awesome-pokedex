import monstersJson from '@/data/pocket-monsters.json';

export interface PocketMonster {
  id: number;
  name: string;
  sprite: string | null;
  speciesId: number;
  evolutionIds: number[];
}

export const getMonsters = (): PocketMonster[] =>
  monstersJson as PocketMonster[];

export const formatMonsterName = (name: string): string =>
  name
    .split('-')
    .map((part) => part.charAt(0).toUpperCase() + part.slice(1))
    .join(' ');

export const formatDexNumber = (id: number): string =>
  `#${String(id).padStart(4, '0')}`;
