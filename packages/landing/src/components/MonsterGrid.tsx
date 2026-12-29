'use client';

import { useMemo, useState } from 'react';

import { formatDexNumber, formatMonsterName, type PocketMonster } from '@/lib/monsters';

interface MonsterGridProps {
  monsters: PocketMonster[];
}

export const MonsterGrid = ({ monsters }: MonsterGridProps) => {
  const [query, setQuery] = useState('');
  const filtered = useMemo(() => {
    const needle = query.trim().toLowerCase();
    if (needle === '') return monsters;
    return monsters.filter(
      (monster) =>
        monster.name.includes(needle) || String(monster.id) === needle
    );
  }, [monsters, query]);

  return (
    <div className="flex flex-col gap-4">
      <input
        type="search"
        value={query}
        onChange={(event) => setQuery(event.target.value)}
        placeholder="Search by name or dex number…"
        aria-label="Search pocket monsters"
        className="input input-bordered w-full max-w-md"
      />
      <ul className="grid grid-cols-2 gap-2 sm:grid-cols-4 md:grid-cols-6 lg:grid-cols-8">
        {filtered.map((monster) => (
          <li
            key={monster.id}
            className="border-base-300 bg-base-100 flex flex-col items-center gap-1 rounded-2xl border p-3"
          >
            {monster.sprite !== null ? (
              // eslint-disable-next-line @next/next/no-img-element
              <img
                src={monster.sprite}
                alt={formatMonsterName(monster.name)}
                width={96}
                height={96}
                loading="lazy"
                className="h-24 w-24 [image-rendering:pixelated]"
              />
            ) : (
              <div className="bg-base-200 h-24 w-24 rounded-full" />
            )}
            <span className="text-center text-sm font-medium">
              {formatMonsterName(monster.name)}
            </span>
            <span className="text-base-content/50 font-mono text-xs tabular-nums">
              {formatDexNumber(monster.id)}
            </span>
          </li>
        ))}
      </ul>
      {filtered.length === 0 && (
        <p className="text-base-content/60 py-8 text-center text-sm">
          No monsters match “{query}”.
        </p>
      )}
    </div>
  );
};
