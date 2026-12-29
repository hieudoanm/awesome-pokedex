// PokéAPI index pagination and detail-document fetching/caching.

import { mkdir, readFile, writeFile } from 'node:fs/promises';
import { join } from 'node:path';

import { fetchJson } from '../net.ts';
import {
  POKEAPI_POKEMON_URL,
  type JsonObject,
  type PokemonListItem,
  type PokemonListPage,
} from '../pokeapi.ts';

export const fetchPokemonIndex = async (
  limit?: number
): Promise<PokemonListItem[]> => {
  const results: PokemonListItem[] = [];
  let next: string | null = `${POKEAPI_POKEMON_URL}?limit=100`;
  let expectedCount: number | undefined;

  while (next !== null) {
    const page: PokemonListPage = await fetchJson<PokemonListPage>(next);
    expectedCount = page.count;
    results.push(...page.results);
    next = page.next;
    if (limit !== undefined && results.length >= limit) break;
  }

  const selected = results.slice(0, limit);
  console.log(
    `indexed ${selected.length} Pokémon (${expectedCount ?? results.length} available)`
  );
  return selected;
};

const idFromUrl = (url: string): string => {
  const parts = url.split('/').filter(Boolean);
  return parts[parts.length - 1] ?? url;
};

const readCachedPokemon = async (path: string): Promise<JsonObject | null> => {
  try {
    const parsed: unknown = JSON.parse(await readFile(path, 'utf8'));
    const objectLike =
      typeof parsed === 'object' && parsed !== null && !Array.isArray(parsed);
    return objectLike ? (parsed as JsonObject) : null;
  } catch {
    return null;
  }
};

export const fetchPokemonDetail = async (
  summary: PokemonListItem,
  cacheDir: string,
  refresh: boolean
): Promise<JsonObject> => {
  const id = idFromUrl(summary.url);
  const cachePath = join(cacheDir, `${id}.json`);
  const cached = refresh ? null : await readCachedPokemon(cachePath);
  const detail = cached ?? (await fetchJson<JsonObject>(summary.url));

  if (cached === null) {
    await mkdir(cacheDir, { recursive: true });
    await writeFile(cachePath, `${JSON.stringify(detail)}\n`);
  }

  const pokemonId = typeof detail.id === 'number' ? String(detail.id) : id;
  return {
    ...detail,
    _id: pokemonId,
    _fetchedAt: new Date().toISOString(),
    _sourceUrl: summary.url,
  };
};
