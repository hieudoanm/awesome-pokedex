import { fireEvent, render, screen } from '@testing-library/react';
import { describe, expect, it, vi } from 'vitest';
import { MonsterGrid } from '../MonsterGrid';

vi.mock('next/navigation', () => ({
  useRouter: () => ({ push: vi.fn(), replace: vi.fn(), prefetch: vi.fn() }),
  usePathname: () => '/',
  useSearchParams: () => new URLSearchParams(),
  useParams: () => ({}),
}));

describe('MonsterGrid', () => {
  const monsters = [
    {
      id: 1,
      name: 'bulbasaur',
      sprite: 'https://example.com/1.png',
      speciesId: 1,
      evolutionIds: [1],
    },
    {
      id: 25,
      name: 'pikachu',
      sprite: null,
      speciesId: 25,
      evolutionIds: [25],
    },
  ];

  it('renders names, dex numbers and sprites', () => {
    render(<MonsterGrid monsters={monsters} />);
    expect(screen.getByText('Bulbasaur')).toBeTruthy();
    expect(screen.getByText('Pikachu')).toBeTruthy();
    expect(screen.getByText('#0001')).toBeTruthy();
    expect(screen.getByAltText('Bulbasaur')).toBeTruthy();
  });

  it('filters by name and shows empty state', () => {
    render(<MonsterGrid monsters={monsters} />);
    const input = screen.getByRole('searchbox');
    fireEvent.change(input, { target: { value: 'pika' } });
    expect(screen.queryByText('Bulbasaur')).toBeNull();
    expect(screen.getByText('Pikachu')).toBeTruthy();
    fireEvent.change(input, { target: { value: 'missingno' } });
    expect(screen.getByText(/No monsters match/)).toBeTruthy();
  });
});
