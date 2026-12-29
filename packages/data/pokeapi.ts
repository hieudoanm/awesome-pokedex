// Shared PokéAPI document and sprite helpers. Pure TypeScript — safe to test
// and reuse without filesystem or network side effects.

export type JsonValue =
  string | number | boolean | null | JsonValue[] | JsonObject;
export type JsonObject = { [key: string]: JsonValue };

export interface PokemonListItem {
  name: string;
  url: string;
}

export interface PokemonListPage {
  count: number;
  next: string | null;
  previous: string | null;
  results: PokemonListItem[];
}

export interface SpriteDownload {
  url: string;
  relativePath: string;
}

export const POKEAPI_POKEMON_URL = 'https://pokeapi.co/api/v2/pokemon/';

export const isJsonObject = (value: JsonValue): value is JsonObject =>
  typeof value === 'object' && value !== null && !Array.isArray(value);

export const collectSpriteUrls = (sprites: JsonValue | undefined): string[] => {
  const urls: string[] = [];
  const walk = (value: JsonValue | undefined): void => {
    if (typeof value === 'string') {
      if (/^https?:\/\//.test(value)) urls.push(value);
      return;
    }
    if (Array.isArray(value)) {
      for (const item of value) walk(item);
      return;
    }
    if (value !== null && typeof value === 'object') {
      for (const item of Object.values(value)) walk(item);
    }
  };
  walk(sprites);
  return [...new Set(urls)];
};

const cleanSegment = (segment: string): string => {
  let decoded = segment;
  try {
    decoded = decodeURIComponent(segment);
  } catch {
    // Keep the original segment if it is not valid URI encoding.
  }
  return decoded.replace(/[^A-Za-z0-9._-]/g, '_');
};

const cleanPath = (path: string): string =>
  path
    .split('/')
    .filter((segment) => segment !== '' && segment !== '.' && segment !== '..')
    .map(cleanSegment)
    .join('/');

export const localPathForSpriteUrl = (url: string): string => {
  const parsed = new URL(url);
  const upstreamPrefix = '/PokeAPI/sprites/master/sprites/';
  if (
    parsed.hostname === 'raw.githubusercontent.com' &&
    parsed.pathname.startsWith(upstreamPrefix)
  ) {
    return `sprites/${cleanPath(parsed.pathname.slice(upstreamPrefix.length))}`;
  }
  return `sprites/external/${cleanSegment(parsed.hostname)}/${cleanPath(parsed.pathname)}`;
};

export const rewriteSpriteUrls = (
  value: JsonValue | undefined
): JsonValue | undefined => {
  if (typeof value === 'string') {
    return /^https?:\/\//.test(value) ? localPathForSpriteUrl(value) : value;
  }
  if (Array.isArray(value)) {
    return value.map((item) => rewriteSpriteUrls(item) ?? null);
  }
  if (value !== null && typeof value === 'object') {
    const rewritten: JsonObject = {};
    for (const [key, item] of Object.entries(value)) {
      rewritten[key] = rewriteSpriteUrls(item) ?? null;
    }
    return rewritten;
  }
  return value;
};

export const spriteDownloadsFor = (
  documents: JsonObject[]
): SpriteDownload[] => {
  const downloads = new Map<string, string>();
  for (const document of documents) {
    for (const url of collectSpriteUrls(document.sprites)) {
      downloads.set(url, localPathForSpriteUrl(url));
    }
  }
  return [...downloads.entries()].map(([url, relativePath]) => ({
    url,
    relativePath,
  }));
};
