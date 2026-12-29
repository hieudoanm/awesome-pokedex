import { fireEvent, render, screen } from '@testing-library/react';
import { describe, expect, it } from 'vitest';
import NewsFeed from '../NewsFeed';
import type { NewsItem } from '@/lib/news';

const item = (index: number): NewsItem => ({
  title: `Item ${index}`,
  url: `https://example.test/${index}`,
  source: 'example.test',
  published: '2026-01-01',
});

describe('NewsFeed', () => {
  it('renders items with source and publication metadata', () => {
    const { container } = render(<NewsFeed items={[item(1)]} />);

    expect(screen.getByRole('link', { name: 'Item 1' })).toHaveAttribute(
      'href',
      'https://example.test/1'
    );
    expect(container.innerHTML).toContain('example.test · 2026-01-01');
  });

  it('renders empty state with no items', () => {
    const { container } = render(<NewsFeed items={[]} />);
    expect(container.querySelector('ol')).toBeInTheDocument();
    expect(
      screen.queryByRole('button', { name: 'More' })
    ).not.toBeInTheDocument();
  });

  it('shows the next page when More is activated', () => {
    const items = Array.from({ length: 31 }, (_, index) => item(index + 1));
    render(<NewsFeed items={items} />);

    expect(screen.queryByText('Item 31')).not.toBeInTheDocument();
    fireEvent.click(screen.getByRole('button', { name: 'More' }));
    expect(screen.getByText('Item 31')).toBeInTheDocument();
    expect(
      screen.queryByRole('button', { name: 'More' })
    ).not.toBeInTheDocument();
  });
});
