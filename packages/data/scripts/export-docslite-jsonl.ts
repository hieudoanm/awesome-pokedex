// Export every collection in db/pokeapi.docslite as db/<collection>.jsonl.
// Run: node scripts/export-docslite-jsonl.ts

import { spawn } from 'node:child_process';
import { createWriteStream, type WriteStream } from 'node:fs';
import { mkdir, rename, rm } from 'node:fs/promises';
import { once } from 'node:events';
import { dirname, join } from 'node:path';
import { createInterface } from 'node:readline';
import { fileURLToPath } from 'node:url';

import { resolveDocslite } from './docslite.ts';

interface CollectionOutput {
  count: number;
  finalPath: string;
  stream: WriteStream;
  temporaryPath: string;
}

const HERE = dirname(fileURLToPath(import.meta.url));
const DATA_DIR = join(HERE, '..');
const DB_DIR = join(DATA_DIR, 'db');
const DB_PATH = join(DB_DIR, 'pokeapi.docslite');

const collectionName = (line: string): string => {
  const parsed: unknown = JSON.parse(line);
  if (
    typeof parsed !== 'object' ||
    parsed === null ||
    Array.isArray(parsed) ||
    !('_collection' in parsed) ||
    typeof parsed._collection !== 'string'
  ) {
    throw new Error('docslite JSONL row is missing a string _collection');
  }
  const name = parsed._collection;
  if (!/^[A-Za-z0-9_-]+$/.test(name)) {
    throw new Error(`unsafe collection name in export: ${name}`);
  }
  return name;
};

const withoutCollectionField = (line: string): string => {
  const parsed = JSON.parse(line) as Record<string, unknown>;
  delete parsed._collection;
  return `${JSON.stringify(parsed)}\n`;
};

const writeRow = async (
  outputs: Map<string, CollectionOutput>,
  line: string
): Promise<void> => {
  const collection = collectionName(line);
  let output = outputs.get(collection);
  if (output === undefined) {
    const finalPath = join(DB_DIR, `${collection}.jsonl`);
    const temporaryPath = `${finalPath}.tmp-${process.pid}`;
    output = {
      count: 0,
      finalPath,
      stream: createWriteStream(temporaryPath),
      temporaryPath,
    };
    outputs.set(collection, output);
  }

  output.count += 1;
  if (!output.stream.write(withoutCollectionField(line))) {
    await once(output.stream, 'drain');
  }
};

const closeOutputs = async (
  outputs: Map<string, CollectionOutput>
): Promise<void> => {
  for (const output of outputs.values()) {
    output.stream.end();
    await once(output.stream, 'finish');
    await rename(output.temporaryPath, output.finalPath);
  }
};

const exportJsonl = async (): Promise<void> => {
  await mkdir(DB_DIR, { recursive: true });
  const child = spawn(
    resolveDocslite(),
    ['--db', DB_PATH, 'export', '-', '--jsonl'],
    { stdio: ['ignore', 'pipe', 'pipe'] }
  );
  const outputs = new Map<string, CollectionOutput>();
  let stderr = '';
  child.stderr.setEncoding('utf8');
  child.stderr.on('data', (chunk: string) => {
    stderr += chunk;
  });

  try {
    const lines = createInterface({ input: child.stdout });
    for await (const line of lines) {
      if (line.trim() !== '') await writeRow(outputs, line);
    }
    const [code] = await once(child, 'close');
    if (code !== 0) {
      throw new Error(`docslite export exited with ${code}: ${stderr.trim()}`);
    }
    await closeOutputs(outputs);
  } catch (error) {
    child.kill();
    for (const output of outputs.values()) {
      output.stream.destroy();
      await rm(output.temporaryPath, { force: true });
    }
    throw error;
  }

  for (const [collection, output] of [...outputs.entries()].sort()) {
    console.log(`wrote ${output.count} rows → ${output.finalPath}`);
  }
};

exportJsonl().catch((error: unknown) => {
  console.error(error instanceof Error ? error.message : String(error));
  process.exitCode = 1;
});
