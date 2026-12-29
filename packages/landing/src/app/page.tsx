import type { Metadata } from 'next';
import Link from 'next/link';
import { PiArrowRight } from 'react-icons/pi';

import { getMonsters } from '@/lib/monsters';

export const metadata: Metadata = {
  alternates: { canonical: '/' },
};

const HomePage = () => {
  const count = getMonsters().length;
  return (
    <main className="mx-auto flex w-full max-w-3xl flex-col items-center gap-8 px-4 py-24 text-center">
      <h1 className="text-5xl font-bold tracking-tight">Awesome Pokédex</h1>
      <p className="text-base-content/70 max-w-xl text-lg">
        A machine-readable Pokédex — {count.toLocaleString()} pocket monsters
        ingested from PokéAPI, validated in CI and rendered as a fast static
        site.
      </p>
      <Link href="/monsters" className="btn btn-primary rounded-full">
        Browse the monsters
        <PiArrowRight aria-hidden />
      </Link>
    </main>
  );
};

export default HomePage;
