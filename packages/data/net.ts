// Small network/concurrency utilities shared by the ingestion scripts.

export interface FetchOptions {
  attempts?: number;
  delayMs?: number;
}

export const USER_AGENT = 'awesome-pokedex-data-ingest/0.1';

export const sleep = (ms: number): Promise<void> =>
  new Promise((resolve) => setTimeout(resolve, ms));

const retryDelay = (response: Response, fallbackMs: number): number => {
  const retryAfter = response.headers.get('retry-after');
  if (retryAfter === null) return fallbackMs;
  const seconds = Number(retryAfter);
  return Number.isFinite(seconds) ? seconds * 1000 : fallbackMs;
};

const responseError = async (response: Response): Promise<Error> => {
  const body = await response.text();
  const suffix = body === '' ? '' : `: ${body.slice(0, 160)}`;
  return new Error(
    `GET ${response.url} failed with ${response.status} ${response.statusText}${suffix}`
  );
};

const fetchResponse = async (
  url: string,
  options: FetchOptions = {}
): Promise<Response> => {
  const attempts = options.attempts ?? 3;
  const delayMs = options.delayMs ?? 500;
  let lastError: Error | undefined;

  for (let attempt = 1; attempt <= attempts; attempt++) {
    try {
      const response = await fetch(url, {
        headers: { 'user-agent': USER_AGENT, accept: 'application/json' },
      });
      if (response.ok) return response;

      lastError = await responseError(response);
      const retriable = response.status === 429 || response.status >= 500;
      if (!retriable || attempt === attempts) break;
      await sleep(retryDelay(response, delayMs * attempt));
    } catch (error) {
      lastError = error instanceof Error ? error : new Error(String(error));
      if (attempt === attempts) break;
      await sleep(delayMs * attempt);
    }
  }

  throw lastError ?? new Error(`GET ${url} failed`);
};

export const fetchJson = async <T>(
  url: string,
  options: FetchOptions = {}
): Promise<T> => {
  const response = await fetchResponse(url, options);
  return (await response.json()) as T;
};

export const fetchBinary = async (
  url: string,
  options: FetchOptions = {}
): Promise<Uint8Array> => {
  const response = await fetchResponse(url, options);
  return new Uint8Array(await response.arrayBuffer());
};

export const mapConcurrent = async <Item, Result>(
  items: Item[],
  concurrency: number,
  mapper: (item: Item, index: number) => Promise<Result>,
  onProgress?: (completed: number, total: number) => void
): Promise<Result[]> => {
  const results = new Array<Result>(items.length);
  let nextIndex = 0;
  let completed = 0;
  const workerCount = Math.max(1, Math.min(concurrency, items.length));

  const workers = Array.from({ length: workerCount }, async () => {
    while (nextIndex < items.length) {
      const index = nextIndex;
      nextIndex += 1;
      results[index] = await mapper(items[index], index);
      completed += 1;
      onProgress?.(completed, items.length);
    }
  });

  await Promise.all(workers);
  return results;
};

export const formatBytes = (bytes: number): string => {
  if (bytes < 1024) return `${bytes} B`;
  const units = ['KiB', 'MiB', 'GiB', 'TiB'];
  let value = bytes;
  let unit = 'B';
  for (const next of units) {
    if (value < 1024) break;
    value /= 1024;
    unit = next;
  }
  return `${value.toFixed(1)} ${unit}`;
};
