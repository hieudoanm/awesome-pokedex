// docslite database writer for the synchronized Pokémon corpus.

import { mkdir, rename, rm } from 'node:fs/promises';
import { dirname, join } from 'node:path';

import { POKEAPI_POKEMON_URL, type JsonObject } from '../pokeapi.ts';
import { runDocslite } from './docslite.ts';
import type { ImageSyncResult } from './images.ts';

export const writeDatabase = async (
  documents: JsonObject[],
  images: ImageSyncResult,
  startedAt: string,
  indexedCount: number,
  databasePath: string
): Promise<void> => {
  const temporaryDb = join(
    dirname(databasePath),
    `.pokeapi-${process.pid}.docslite`
  );
  await mkdir(dirname(databasePath), { recursive: true });
  await rm(temporaryDb, { force: true });
  await rm(`${temporaryDb}.lock`, { force: true });

  console.log('writing pokeapi.docslite through docslite…');
  await runDocslite(
    ['--db', temporaryDb, 'insert-many', 'pokemon', '-'],
    JSON.stringify(documents)
  );

  const metadata: JsonObject = {
    _id: 'latest',
    completedAt: new Date().toISOString(),
    imageSync: images as unknown as JsonObject,
    indexedCount,
    pokemonCount: documents.length,
    source: POKEAPI_POKEMON_URL,
    startedAt,
  };
  await runDocslite(
    ['--db', temporaryDb, 'insert-many', 'sync_metadata', '-'],
    JSON.stringify([metadata])
  );

  await rename(temporaryDb, databasePath);
  await rm(`${temporaryDb}.lock`, { force: true });
  console.log(`wrote ${documents.length} documents → ${databasePath}`);
};
