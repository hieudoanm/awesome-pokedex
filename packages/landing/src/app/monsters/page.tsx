import type { Metadata } from 'next';

import { MonsterGrid } from '@/components/MonsterGrid';
import { getMonsters } from '@/lib/monsters';

export const metadata: Metadata = {
  title: 'Pocket Monsters',
  description: 'All 1,351 pocket monsters from PokéAPI — searchable by name.',
};

const MonstersPage = () => {
  const monsters = getMonsters();
  return (
    <main className="mx-auto flex w-full max-w-6xl flex-col gap-6 px-4 py-8">
      <header className="flex flex-col gap-1">
        <h1 className="text-3xl font-bold">Pocket Monsters</h1>
        <p className="text-base-content/60 text-sm">
          {monsters.length.toLocaleString()} species from PokéAPI
        </p>
      </header>
      <MonsterGrid monsters={monsters} />
    </main>
  );
};

export default MonstersPage;
