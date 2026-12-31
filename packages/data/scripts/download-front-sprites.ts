import { createReadStream, existsSync } from 'node:fs';
import { mkdir, rename, stat, writeFile } from 'node:fs/promises';
import { dirname, join } from 'node:path';
import { createInterface } from 'node:readline';
import { fileURLToPath } from 'node:url';

import { fetchBinary, formatBytes, mapConcurrent } from '../net.ts';

const HERE = dirname(fileURLToPath(import.meta.url));
const SOURCE = join(HERE, '..', 'db', 'pokemon.jsonl');
const OUTPUT_DIR = join(HERE, '..', '..', 'assets', 'images', 'front');
const CONCURRENCY = 12;

interface FrontSprite {
  id: number;
  name: string;
  url: string;
  outputPath: string;
}

interface DownloadFailure {
  id: number;
  name: string;
  error: string;
}

const nonEmptyFileExists = async (path: string): Promise<boolean> => {
  try {
    return (await stat(path)).size > 0;
  } catch {
    return false;
  }
};

const loadFrontSprites = async (): Promise<{
  missing: number;
  sprites: FrontSprite[];
}> => {
  if (!existsSync(SOURCE)) {
    throw new Error(
      'db/pokemon.jsonl is missing — run scripts/export-docslite-jsonl.ts first'
    );
  }

  const sprites: FrontSprite[] = [];
  let missing = 0;
  const lines = createInterface({
    input: createReadStream(SOURCE),
    crlfDelay: Infinity,
  });

  for await (const line of lines) {
    if (line.trim() === '') continue;
    const document = JSON.parse(line) as {
      id?: number;
      name?: string;
      sprites?: { front_default?: string | null };
    };
    const url = document.sprites?.front_default;
    if (
      typeof document.id !== 'number' ||
      document.name === undefined ||
      url === undefined
    ) {
      continue;
    }
    if (url === null) {
      missing += 1;
      continue;
    }
    sprites.push({
      id: document.id,
      name: document.name,
      url,
      outputPath: join(OUTPUT_DIR, `${document.id}.png`),
    });
  }

  return { missing, sprites };
};

const run = async (): Promise<void> => {
  const { missing, sprites } = await loadFrontSprites();
  await mkdir(OUTPUT_DIR, { recursive: true });

  let downloaded = 0;
  let reused = 0;
  let bytesWritten = 0;
  const failures: DownloadFailure[] = [];

  await mapConcurrent(
    sprites,
    CONCURRENCY,
    async (sprite) => {
      try {
        if (await nonEmptyFileExists(sprite.outputPath)) {
          reused += 1;
          return;
        }
        const bytes = await fetchBinary(sprite.url, {
          attempts: 3,
          delayMs: 750,
        });
        const temporaryPath = `${sprite.outputPath}.tmp-${process.pid}`;
        await writeFile(temporaryPath, bytes);
        await rename(temporaryPath, sprite.outputPath);
        downloaded += 1;
        bytesWritten += bytes.byteLength;
      } catch (error) {
        failures.push({
          id: sprite.id,
          name: sprite.name,
          error: error instanceof Error ? error.message : String(error),
        });
      }
    },
    (completed, total) => {
      if (completed % 100 === 0 || completed === total) {
        console.log(`front sprites: ${completed}/${total}`);
      }
    }
  );

  console.log(
    `front sprites: ${downloaded} downloaded, ${reused} reused, ${missing} without front_default, ${formatBytes(bytesWritten)} written`
  );

  if (failures.length > 0) {
    for (const failure of failures.slice(0, 20)) {
      console.error(`failed ${failure.id} ${failure.name}: ${failure.error}`);
    }
    throw new Error(`${failures.length} front sprite downloads failed`);
  }
};

run();
