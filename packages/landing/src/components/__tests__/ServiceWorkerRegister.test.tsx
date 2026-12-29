import { render, waitFor } from '@testing-library/react';
import { afterEach, describe, expect, it, vi } from 'vitest';

const importRegister = async () =>
  (await import('../ServiceWorkerRegister')).default;

const removeServiceWorker = () => {
  Reflect.deleteProperty(navigator, 'serviceWorker');
};

afterEach(() => {
  vi.unstubAllEnvs();
  vi.resetModules();
  removeServiceWorker();
});

describe('ServiceWorkerRegister', () => {
  it('renders nothing and does not register outside production', async () => {
    vi.stubEnv('NODE_ENV', 'test');
    const register = vi.fn();
    Object.defineProperty(navigator, 'serviceWorker', {
      configurable: true,
      value: { register },
    });
    const ServiceWorkerRegister = await importRegister();

    const { container } = render(<ServiceWorkerRegister />);

    expect(container.innerHTML).toBe('');
    expect(register).not.toHaveBeenCalled();
  });

  it('does nothing in production when service workers are unsupported', async () => {
    vi.stubEnv('NODE_ENV', 'production');
    removeServiceWorker();
    const ServiceWorkerRegister = await importRegister();

    const { container } = render(<ServiceWorkerRegister />);

    expect(container.innerHTML).toBe('');
  });

  it('registers the scoped service worker in production', async () => {
    vi.stubEnv('NODE_ENV', 'production');
    const register = vi.fn().mockResolvedValue(undefined);
    Object.defineProperty(navigator, 'serviceWorker', {
      configurable: true,
      value: { register },
    });
    const ServiceWorkerRegister = await importRegister();

    render(<ServiceWorkerRegister />);

    await waitFor(() => {
      expect(register).toHaveBeenCalledWith('/awesome-pokedex/sw.js', {
        scope: '/awesome-pokedex/',
        updateViaCache: 'none',
      });
    });
  });
});
