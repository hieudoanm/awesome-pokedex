import type { Metadata, Viewport } from 'next';
import { Inter } from 'next/font/google';
import type { FC, ReactNode } from 'react';
import Footer from '@/components/molecules/Footer';
import Navbar from '@/components/molecules/Navbar';
import ServiceWorkerRegister from '@/components/ServiceWorkerRegister';
import './globals.css';

const THEME_INIT_SCRIPT = `(function(){try{var t=localStorage.getItem('awesome-pokedex-theme');if(!t){t='awesome-pokedex-light';}document.documentElement.setAttribute('data-theme',t);}catch(e){}})();`;

const inter = Inter({ subsets: ['latin'] });

const GITHUB = 'https://github.com/hieudoanm/awesome-pokedex';
const BASE = process.env.NODE_ENV === 'production' ? '/awesome-pokedex' : '';
const LOGO =
  process.env.NODE_ENV === 'production'
    ? '/awesome-pokedex/logo.svg'
    : '/logo.svg';

const SITE_URL = 'https://hieudoanm.github.io/awesome-pokedex';

export const metadata: Metadata = {
  metadataBase: new URL(SITE_URL),
  title: {
    default: 'Awesome Pokédex — structured pokedex database',
    template: '%s — Awesome Pokédex',
  },
  description:
    'A machine-readable Pokédex — species data ingested from PokéAPI, validated in CI and rendered as a fast static site.',
  icons: {
    icon: [
      { url: `${BASE}/favicon.ico`, sizes: 'any' },
      { url: `${BASE}/favicon.svg`, type: 'image/svg+xml' },
    ],
    apple: `${BASE}/apple-touch-icon.png`,
  },
  manifest: `${BASE}/manifest.json`,
  keywords: [
    'pokedex',
    'awesome list',
    'brain research',
    'neurotech',
    'directory',
  ],
  authors: [{ name: 'hieudoan', url: GITHUB }],
  category: 'science',
  openGraph: {
    title: 'Awesome Pokédex — structured pokedex database',
    description:
      'Companies, tools, datasets, courses and communities across the pokedex landscape — structured, searchable and machine-readable.',
    images: ['/og.png'],
  },
  twitter: { card: 'summary_large_image', images: ['/og.png'] },
};

const JSON_LD = {
  '@context': 'https://schema.org',
  '@graph': [
    {
      '@type': 'WebSite',
      name: 'Awesome Pokédex',
      url: `${SITE_URL}/`,
      description:
        'A machine-readable Pokédex — species data ingested from PokéAPI, validated in CI and rendered as a fast static site.',
    },
    {
      '@type': 'Dataset',
      name: 'Awesome Pokédex Resource Database',
      url: `${SITE_URL}/data/pocket-monsters.json`,
      description:
        'Structured pokedex resource records with stable identifiers, taxonomy, verification metadata and decision metadata.',
      license: 'https://creativecommons.org/publicdomain/zero/1.0/',
      distribution: [
        {
          '@type': 'DataDownload',
          encodingFormat: 'text/csv',
          contentUrl: `${SITE_URL}/data/pocket-monsters.json`,
        },
        {
          '@type': 'DataDownload',
          encodingFormat: 'application/json',
          contentUrl: `${SITE_URL}/data/pocket-monsters.json`,
        },
      ],
    },
  ],
};

export const viewport: Viewport = {
  themeColor: '#10182b',
};

const RootLayout: FC<{ children: ReactNode }> = ({ children }) => {
  return (
    <html
      lang="en"
      data-theme="awesome-pokedex-light"
      suppressHydrationWarning
      className={`h-full scroll-smooth antialiased motion-reduce:scroll-auto ${inter.className}`}>
      <body className="flex min-h-full flex-col" suppressHydrationWarning>
        <script dangerouslySetInnerHTML={{ __html: THEME_INIT_SCRIPT }} />
        <script
          type="application/ld+json"
          dangerouslySetInnerHTML={{ __html: JSON.stringify(JSON_LD) }}
        />
        <ServiceWorkerRegister />
        <Navbar
          name="Awesome Pokédex"
          logoSrc={LOGO}
          links={[]}
          githubUrl={GITHUB}
        />
        {children}
        <Footer
          name="Awesome Pokédex"
          tagline="Structured pokedex database · CC0"
          githubUrl={GITHUB}
        />
      </body>
    </html>
  );
};

export default RootLayout;
