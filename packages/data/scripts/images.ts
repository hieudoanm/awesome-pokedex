// Incremental sprite mirror downloader for packages/assets.

import { mkdir, rename, stat, statfs, writeFile } from 'node:fs/promises';
import { dirname, join } from 'node:path';

import { fetchBinary, mapConcurrent } from '../net.ts';
import type { SpriteDownload } from '../pokeapi.ts';

export interface ImageFailure {
  url: string;
  error: string;
}

export interface ImageSyncResult {
  bytesWritten: number;
  discovered: number;
  downloaded: number;
  failed: number;
  failures: ImageFailure[];
  reused: number;
  status: 'completed' | 'failed' | 'insufficient-space' | 'skipped';
}

const MINIMUM_FREE_BYTES = 512 * 1024 * 1024;

const nonEmptyFileExists = async (path: string): Promise<boolean> => {
  try {
    return (await stat(path)).size > 0;
  } catch {
    return false;
  }
};

const availableBytes = async (path: string): Promise<number> => {
  const stats = await statfs(path);
  return Number(stats.bavail) * Number(stats.bsize);
};

const recordFailure = (
  result: ImageSyncResult,
  download: SpriteDownload,
  error: unknown
): void => {
  result.failed += 1;
  if (result.failures.length < 20) {
    result.failures.push({
      url: download.url,
      error: error instanceof Error ? error.message : String(error),
    });
  }
};

export const downloadSprites = async (
  downloads: SpriteDownload[],
  assetsDir: string,
  concurrency: number
): Promise<ImageSyncResult> => {
  const result: ImageSyncResult = {
    bytesWritten: 0,
    discovered: downloads.length,
    downloaded: 0,
    failed: 0,
    failures: [],
    reused: 0,
    status: 'completed',
  };
  let insufficientSpace = false;

  await mkdir(assetsDir, { recursive: true });
  await mapConcurrent(
    downloads,
    concurrency,
    async (download) => {
      if (insufficientSpace) return;
      const outputPath = join(assetsDir, download.relativePath);
      try {
        if (await nonEmptyFileExists(outputPath)) {
          result.reused += 1;
          return;
        }
        if ((await availableBytes(assetsDir)) < MINIMUM_FREE_BYTES) {
          insufficientSpace = true;
          throw new Error('insufficient free disk space for sprite corpus');
        }

        const bytes = await fetchBinary(download.url, {
          attempts: 3,
          delayMs: 750,
        });
        await mkdir(dirname(outputPath), { recursive: true });
        const temporaryPath = `${outputPath}.tmp-${process.pid}`;
        await writeFile(temporaryPath, bytes);
        await rename(temporaryPath, outputPath);
        result.downloaded += 1;
        result.bytesWritten += bytes.byteLength;
      } catch (error) {
        recordFailure(result, download, error);
      }
    },
    (completed, total) => {
      if (completed % 250 === 0 || completed === total) {
        console.log(`images: ${completed}/${total}`);
      }
    }
  );

  if (insufficientSpace) result.status = 'insufficient-space';
  else if (result.failed > 0) result.status = 'failed';
  return result;
};

export const skippedImages = (discovered: number): ImageSyncResult => ({
  bytesWritten: 0,
  discovered,
  downloaded: 0,
  failed: 0,
  failures: [],
  reused: 0,
  status: 'skipped',
});
