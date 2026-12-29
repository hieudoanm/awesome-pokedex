// Sync every PokéAPI Pokémon detail document into docslite. Sprite files are
// not mirrored unless --download-images is passed explicitly.
// Run: node scripts/sync-pokeapi.ts

import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

import { formatBytes, mapConcurrent } from '../net.ts';
import { spriteDownloadsFor } from '../pokeapi.ts';
import { writeDatabase } from './database.ts';
import { downloadSprites, skippedImages } from './images.ts';
import { fetchPokemonDetail, fetchPokemonIndex } from './pokemon.ts';

interface SyncOptions {
  assetConcurrency: number;
  concurrency: number;
  help: boolean;
  limit?: number;
  refresh: boolean;
  downloadImages: boolean;
}

const HERE = dirname(fileURLToPath(import.meta.url));
const DATA_DIR = join(HERE, '..');
const REPO_ROOT = join(DATA_DIR, '..', '..');
const CACHE_DIR = join(DATA_DIR, '.cache', 'pokeapi', 'pokemon');
const DB_PATH = join(DATA_DIR, 'db', 'pokeapi.docslite');
const ASSETS_DIR = join(REPO_ROOT, 'packages', 'assets');

const positiveInteger = (value: string, flag: string): number => {
  const parsed = Number(value);
  if (!Number.isInteger(parsed) || parsed < 1) {
    throw new Error(`${flag} expects a positive integer, got "${value}"`);
  }
  return parsed;
};

const parseArgs = (args: string[]): SyncOptions => {
  const options: SyncOptions = {
    assetConcurrency: 8,
    concurrency: 8,
    help: false,
    refresh: false,
    downloadImages: false,
  };

  for (let index = 0; index < args.length; index++) {
    const arg = args[index];
    if (arg === '--help' || arg === '-h') options.help = true;
    else if (arg === '--download-images') options.downloadImages = true;
    else if (arg === '--skip-images') options.downloadImages = false;
    else if (arg === '--refresh') options.refresh = true;
    else if (arg === '--limit') {
      options.limit = positiveInteger(args[++index] ?? '', '--limit');
    } else if (arg === '--concurrency') {
      options.concurrency = positiveInteger(
        args[++index] ?? '',
        '--concurrency'
      );
    } else if (arg === '--asset-concurrency') {
      options.assetConcurrency = positiveInteger(
        args[++index] ?? '',
        '--asset-concurrency'
      );
    } else {
      throw new Error(`unknown argument: ${arg}`);
    }
  }
  return options;
};

const usage = (): string => `Usage: node scripts/sync-pokeapi.ts [options]

Options:
  --limit N               sync only the first N Pokémon (smoke tests)
  --concurrency N         Pokémon detail fetch concurrency (default 8)
  --asset-concurrency N   image download concurrency (default 8)
  --download-images       also mirror sprite images into packages/assets
  --refresh               ignore cached Pokémon detail JSON
  --help                  print this help
`;

const main = async (): Promise<void> => {
  const options = parseArgs(process.argv.slice(2));
  if (options.help) {
    console.log(usage());
    return;
  }

  const startedAt = new Date().toISOString();
  const index = await fetchPokemonIndex(options.limit);
  const documents = await mapConcurrent(
    index,
    options.concurrency,
    (summary) => fetchPokemonDetail(summary, CACHE_DIR, options.refresh),
    (completed, total) => {
      if (completed % 100 === 0 || completed === total) {
        console.log(`pokemon: ${completed}/${total}`);
      }
    }
  );

  const downloads = spriteDownloadsFor(documents);
  console.log(`discovered ${downloads.length} unique sprite images`);
  const images = options.downloadImages
    ? await downloadSprites(downloads, ASSETS_DIR, options.assetConcurrency)
    : skippedImages(downloads.length);

  await writeDatabase(documents, images, startedAt, index.length, DB_PATH);
  console.log(
    `image sync: ${images.status}; downloaded ${images.downloaded}, reused ${images.reused}, failed ${images.failed}, wrote ${formatBytes(images.bytesWritten)}`
  );
  if (images.failed > 0) process.exitCode = 1;
};

main().catch((error: unknown) => {
  console.error(error instanceof Error ? error.message : String(error));
  process.exitCode = 1;
});
