// Minimal docslite CLI adapter used by the PokéAPI importer.

import { spawn, spawnSync } from 'node:child_process';
import { existsSync } from 'node:fs';
import { homedir } from 'node:os';
import { join } from 'node:path';

const canRun = (command: string): boolean => {
  const result = spawnSync(command, ['--version'], {
    encoding: 'utf8',
    stdio: ['ignore', 'pipe', 'pipe'],
  });
  return result.status === 0;
};

export const resolveDocslite = (): string => {
  const configured = process.env.DOCS_LITE_BIN;
  if (configured !== undefined && configured !== '') {
    if (canRun(configured)) return configured;
    throw new Error(`DOCS_LITE_BIN is not executable: ${configured}`);
  }

  const candidates = [
    'docslite',
    join(homedir(), '.local', 'bin', 'docslite'),
    join(
      homedir(),
      'git',
      'github.com',
      'hieudoanm',
      'docslite',
      'target',
      'debug',
      'docslite'
    ),
    join(
      homedir(),
      'git',
      'github.com',
      'hieudoanm',
      'docslite',
      'target',
      'release',
      'docslite'
    ),
  ];

  for (const candidate of candidates) {
    if (candidate.includes('/') && !existsSync(candidate)) continue;
    if (canRun(candidate)) return candidate;
  }

  throw new Error(
    'docslite executable not found; install it or set DOCS_LITE_BIN'
  );
};

export const runDocslite = async (
  args: string[],
  input?: string
): Promise<string> => {
  const command = resolveDocslite();
  return new Promise((resolve, reject) => {
    const child = spawn(command, args, {
      stdio: ['pipe', 'pipe', 'pipe'],
    });
    let stdout = '';
    let stderr = '';

    child.stdout.setEncoding('utf8');
    child.stderr.setEncoding('utf8');
    child.stdout.on('data', (chunk: string) => {
      stdout += chunk;
    });
    child.stderr.on('data', (chunk: string) => {
      stderr += chunk;
    });
    child.on('error', reject);
    child.on('close', (code) => {
      if (code === 0) {
        resolve(stdout);
      } else {
        reject(
          new Error(
            `docslite ${args.join(' ')} exited with ${code}: ${stderr.trim()}`
          )
        );
      }
    });

    if (input === undefined) {
      child.stdin.end();
    } else {
      child.stdin.end(input);
    }
  });
};
