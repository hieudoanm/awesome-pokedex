import { renderToStaticMarkup } from 'react-dom/server';
import type { ReactElement } from 'react';
import { describe, expect, it, vi } from 'vitest';

vi.mock('next/navigation', () => ({
  useRouter: () => ({ push: vi.fn(), replace: vi.fn(), prefetch: vi.fn() }),
  usePathname: () => '/',
  useSearchParams: () => new URLSearchParams(),
  useParams: () => ({}),
}));

describe('home page', () => {
  it('renders the hero and monsters link', async () => {
    const mod = await import('../page');
    const html = renderToStaticMarkup((await mod.default()) as ReactElement);
    expect(html).toContain('Awesome Pok');
    expect(html).toContain('/monsters');
  });
});
