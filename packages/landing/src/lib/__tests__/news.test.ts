import { beforeEach, describe, expect, it, vi } from 'vitest';
import { getNews } from '../news';

const fsMock = vi.hoisted(() => ({ readFileSync: vi.fn() }));

vi.mock('node:fs', () => ({ readFileSync: fsMock.readFileSync }));

beforeEach(() => {
  fsMock.readFileSync.mockReset();
});

describe('getNews', () => {
  it('returns an empty list when news.csv cannot be read', () => {
    fsMock.readFileSync.mockImplementation(() => {
      throw new Error('missing');
    });

    expect(getNews()).toEqual([]);
  });

  it('returns an empty list for an empty file', () => {
    fsMock.readFileSync.mockReturnValue('');

    expect(getNews()).toEqual([]);
  });

  it('parses quoted CSV fields, embedded newlines, CRLF rows, and fallback sources', () => {
    fsMock.readFileSync.mockReturnValue(
      'title,url,source,published\r\n' +
        '"Hello, ""quoted""","https://www.example.com/a,b",Example Source,2026-01-01\r\n' +
        '"Multi\nline",https://example.org/story,,2026-01-02\r\n' +
        'Invalid URL fallback,not-a-url,,2026-01-03\n' +
        '\n' +
        ',https://missing-title.example,Skipped,2026-01-04\n' +
        'Missing URL,,Skipped,2026-01-05\n'
    );

    expect(getNews()).toEqual([
      {
        title: 'Hello, "quoted"',
        url: 'https://www.example.com/a,b',
        source: 'Example Source',
        published: '2026-01-01',
      },
      {
        title: 'Multi\nline',
        url: 'https://example.org/story',
        source: 'example.org',
        published: '2026-01-02',
      },
      {
        title: 'Invalid URL fallback',
        url: 'not-a-url',
        source: '',
        published: '2026-01-03',
      },
    ]);
  });

  it('handles missing optional columns and short rows', () => {
    fsMock.readFileSync.mockReturnValue(
      'title,url\nOnly required columns,https://example.com\nShort row,https://example.net'
    );

    expect(getNews()).toEqual([
      {
        title: 'Only required columns',
        url: 'https://example.com',
        source: 'example.com',
        published: '',
      },
      {
        title: 'Short row',
        url: 'https://example.net',
        source: 'example.net',
        published: '',
      },
    ]);
  });

  it('ignores rows when unterminated quotes consume required fields', () => {
    fsMock.readFileSync.mockReturnValue(
      'title,url,source,published\n"Unterminated,https://example.dev,Source,2026-01-06'
    );

    expect(getNews()).toEqual([]);
  });
});
