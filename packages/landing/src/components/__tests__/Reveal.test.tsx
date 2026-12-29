import { render, screen } from '@testing-library/react';
import { describe, expect, it } from 'vitest';
import Reveal from '../Reveal';

describe('Reveal', () => {
  it('renders children with animate mode', () => {
    render(
      <Reveal
        mode="animate"
        className="custom"
        delay={0.1}
        duration={0.2}
        y={4}>
        <span>animated content</span>
      </Reveal>
    );

    const child = screen.getByText('animated content');
    expect(child).toBeInTheDocument();
    expect(child.parentElement).toHaveClass('custom');
  });

  it('renders children with the default in-view mode', () => {
    render(
      <Reveal>
        <span>in-view content</span>
      </Reveal>
    );

    expect(screen.getByText('in-view content')).toBeInTheDocument();
  });

  it('renders in-view mode explicitly', () => {
    render(
      <Reveal mode="inView" y={0}>
        <span>explicit content</span>
      </Reveal>
    );

    expect(screen.getByText('explicit content')).toBeInTheDocument();
  });
});
