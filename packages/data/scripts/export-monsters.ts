// Distil db/pokemon.jsonl into the landing's pocket-monsters.json —
// id, name and front-default sprite link only.
// Run: node scripts/export-monsters.ts

import { createReadStream, existsSync } from 'node:fs';
import { writeFile } from 'node:fs/promises';
import { dirname, join } from 'node:path';
import { createInterface } from 'node:readline';
import { fileURLToPath } from 'node:url';

const HERE = dirname(fileURLToPath(import.meta.url));
const SOURCE = join(HERE, '..', 'db', 'pokemon.jsonl');
const TARGET = join(
  HERE,
  '..',
  '..',
  'landing',
  'src',
  'data',
  'pocket-monsters.json'
);

interface PocketMonster {
  id: number;
  name: string;
  sprite: string | null;
}

const run = async (): Promise<void> => {
  if (!existsSync(SOURCE)) {
    throw new Error(
      'db/pokemon.jsonl is missing — run scripts/export-docslite-jsonl.ts first'
    );
  }
  const monsters: PocketMonster[] = [];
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
    if (typeof document.id !== 'number' || document.name === undefined) {
      continue;
    }
    monsters.push({
      id: document.id,
      name: document.name,
      sprite: document.sprites?.front_default ?? null,
    });
  }
  monsters.sort((a, b) => a.id - b.id);
  await writeFile(TARGET, `${JSON.stringify(monsters, null, 2)}\n`);
  console.log(`wrote ${monsters.length} monsters → ${TARGET}`);
};

run();
