import { renderToStaticMarkup } from 'react-dom/server';
import type { ReactElement } from 'react';
import { describe, expect, it } from 'vitest';

describe('monsters page', () => {
  it('renders the header with the species count', async () => {
    const mod = await import('../page');
    const html = renderToStaticMarkup((await mod.default()) as ReactElement);
    expect(html).toContain('Pocket Monsters');
    expect(html).toContain('species from Pok');
  });
});
