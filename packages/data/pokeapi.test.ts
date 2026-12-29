import assert from 'node:assert/strict';
import test from 'node:test';

import {
  collectSpriteUrls,
  localPathForSpriteUrl,
  rewriteSpriteUrls,
  spriteDownloadsFor,
  type JsonObject,
} from './pokeapi.ts';

test('collectSpriteUrls recursively collects unique HTTP sprite URLs', () => {
  const sprites: JsonObject = {
    front: 'https://example.com/1.png',
    nested: {
      shiny: 'https://example.com/1.png',
      missing: null,
      other: ['https://example.com/2.webp', 'not-a-url'],
    },
  };

  assert.deepEqual(collectSpriteUrls(sprites), [
    'https://example.com/1.png',
    'https://example.com/2.webp',
  ]);
});

test('localPathForSpriteUrl mirrors upstream sprite layout', () => {
  assert.equal(
    localPathForSpriteUrl(
      'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/home/1.png'
    ),
    'sprites/pokemon/other/home/1.png'
  );
});

test('rewriteSpriteUrls preserves shape while replacing remote URLs', () => {
  const rewritten = rewriteSpriteUrls({
    front:
      'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/1.png',
    missing: null,
  }) as JsonObject;

  assert.equal(rewritten.front, 'sprites/pokemon/1.png');
  assert.equal(rewritten.missing, null);
});

test('spriteDownloadsFor deduplicates URLs across documents', () => {
  const url =
    'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/1.png';
  const downloads = spriteDownloadsFor([
    { sprites: { front: url } },
    { sprites: { nested: { front: url } } },
  ]);

  assert.deepEqual(downloads, [{ url, relativePath: 'sprites/pokemon/1.png' }]);
});
