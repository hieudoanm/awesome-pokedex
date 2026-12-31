// Distil db/pokemon.jsonl into the landing's pocket-monsters.json —
// id, species, evolution-family ids, name and front-default sprite link only.
// Run: node scripts/export-monsters.ts

import { createReadStream, existsSync } from 'node:fs';
import { mkdir, readFile, writeFile } from 'node:fs/promises';
import { dirname, join } from 'node:path';
import { createInterface } from 'node:readline';
import { fileURLToPath } from 'node:url';

import { fetchJson, mapConcurrent } from '../net.ts';

const HERE = dirname(fileURLToPath(import.meta.url));
const SOURCE = join(HERE, '..', 'db', 'pokemon.jsonl');
const EVOLUTION_CACHE = join(
  HERE,
  '..',
  '.cache',
  'evolution-chain-members.json'
);
const TARGET = join(
  HERE,
  '..',
  '..',
  'landing',
  'src',
  'data',
  'pocket-monsters.json'
);
const EVOLUTION_INDEX_URL =
  'https://pokeapi.co/api/v2/evolution-chain/?limit=1000';
const CONCURRENCY = 12;

interface PocketMonster {
  id: number;
  name: string;
  sprite: string | null;
  speciesId: number;
  evolutionIds: number[];
}

interface PokemonDocument {
  id?: number;
  name?: string;
  is_default?: boolean;
  species?: { url?: string };
  sprites?: { front_default?: string | null };
}

interface EvolutionChainNode {
  species?: { url?: string };
  evolves_to?: EvolutionChainNode[];
}

interface EvolutionChainDocument {
  chain?: EvolutionChainNode;
}

const numericIdFromUrl = (url: string | undefined): number | undefined => {
  const match = url?.match(/\/(\d+)\/?$/);
  if (!match) return undefined;
  const id = Number(match[1]);
  return Number.isInteger(id) ? id : undefined;
};

const flattenChain = (node: EvolutionChainNode): number[] => {
  const speciesId = numericIdFromUrl(node.species?.url);
  const descendants = (node.evolves_to ?? []).flatMap(flattenChain);
  return [...new Set([...(speciesId ? [speciesId] : []), ...descendants])];
};

const fetchEvolutionMembers = async (): Promise<number[][]> => {
  const index = await fetchJson<{
    results?: { name: string; url: string }[];
  }>(EVOLUTION_INDEX_URL);
  const results = index.results ?? [];
  const chains = await mapConcurrent(
    results,
    CONCURRENCY,
    async (result) => {
      const document = await fetchJson<EvolutionChainDocument>(result.url);
      return document.chain ? flattenChain(document.chain) : [];
    },
    (completed, total) => {
      if (completed % 100 === 0 || completed === total) {
        console.log(`evolution chains: ${completed}/${total}`);
      }
    }
  );
  return chains.filter((chain) => chain.length > 0);
};

const loadEvolutionMembers = async (): Promise<number[][]> => {
  if (existsSync(EVOLUTION_CACHE)) {
    return JSON.parse(await readFile(EVOLUTION_CACHE, 'utf8')) as number[][];
  }
  const chains = await fetchEvolutionMembers();
  await mkdir(dirname(EVOLUTION_CACHE), { recursive: true });
  await writeFile(EVOLUTION_CACHE, `${JSON.stringify(chains)}\n`);
  return chains;
};

const loadPokemonDocuments = async (): Promise<PokemonDocument[]> => {
  if (!existsSync(SOURCE)) {
    throw new Error(
      'db/pokemon.jsonl is missing — run scripts/export-docslite-jsonl.ts first'
    );
  }
  const documents: PokemonDocument[] = [];
  const lines = createInterface({
    input: createReadStream(SOURCE),
    crlfDelay: Infinity,
  });
  for await (const line of lines) {
    if (line.trim() !== '') documents.push(JSON.parse(line));
  }
  return documents;
};

const evolutionLookup = (chains: number[][]): Map<number, number[]> => {
  const lookup = new Map<number, number[]>();
  for (const chain of chains) {
    for (const speciesId of chain) lookup.set(speciesId, chain);
  }
  return lookup;
};

const run = async (): Promise<void> => {
  const [documents, chains] = await Promise.all([
    loadPokemonDocuments(),
    loadEvolutionMembers(),
  ]);
  const chainBySpecies = evolutionLookup(chains);
  const defaultPokemonBySpecies = new Map<number, number>();

  for (const document of documents) {
    const speciesId = numericIdFromUrl(document.species?.url);
    if (
      document.is_default === true &&
      typeof document.id === 'number' &&
      speciesId !== undefined
    ) {
      defaultPokemonBySpecies.set(speciesId, document.id);
    }
  }

  const monsters: PocketMonster[] = [];
  for (const document of documents) {
    const speciesId = numericIdFromUrl(document.species?.url);
    if (
      typeof document.id !== 'number' ||
      document.name === undefined ||
      speciesId === undefined
    ) {
      continue;
    }
    const speciesChain = chainBySpecies.get(speciesId) ?? [speciesId];
    const evolutionIds = speciesChain
      .map((chainSpeciesId) => defaultPokemonBySpecies.get(chainSpeciesId))
      .filter((id): id is number => id !== undefined);
    monsters.push({
      id: document.id,
      name: document.name,
      sprite: document.sprites?.front_default ?? null,
      speciesId,
      evolutionIds: evolutionIds.length > 0 ? evolutionIds : [document.id],
    });
  }
  monsters.sort((a, b) => a.id - b.id);
  await writeFile(TARGET, `${JSON.stringify(monsters, null, 2)}\n`);
  console.log(`wrote ${monsters.length} monsters → ${TARGET}`);
};

run();
