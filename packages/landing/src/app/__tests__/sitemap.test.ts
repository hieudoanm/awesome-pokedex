import { describe, expect, it } from 'vitest';

describe('sitemap', () => {
  it('produces valid entries with absolute urls', async () => {
    const mod = await import('../sitemap');
    const entries = mod.default();
    expect(entries.length).toBeGreaterThan(0);
    for (const entry of entries) {
      expect(entry.url).toMatch(/^https?:\/\//);
    }
  });

  it('includes the monsters route', async () => {
    const mod = await import('../sitemap');
    const urls = mod.default().map((entry) => entry.url);
    expect(urls.some((url) => url.endsWith('monsters'))).toBe(true);
  });
});
