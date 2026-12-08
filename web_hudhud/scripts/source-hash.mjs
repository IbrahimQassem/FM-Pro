import { createHash } from 'node:crypto';
import { readdir, readFile } from 'node:fs/promises';
import { join, relative } from 'node:path';
import { fileURLToPath } from 'node:url';

const ignoredDirs = new Set(['node_modules', 'dist', 'test']);
const ignoredFiles = new Set([
  '.DS_Store',
  '.env',
  '.env.local',
  '.gitignore',
  'AGENTS.md',
  'README.md',
  '.env.example',
]);

async function collectFiles(rootDir, currentDir = rootDir) {
  const entries = await readdir(currentDir, { withFileTypes: true });
  const files = [];
  for (const entry of entries) {
    if (entry.isDirectory()) {
      if (ignoredDirs.has(entry.name)) continue;
      files.push(...await collectFiles(rootDir, join(currentDir, entry.name)));
      continue;
    }
    if (!entry.isFile() || ignoredFiles.has(entry.name) || entry.name.startsWith('.env.')) continue;
    const fullPath = join(currentDir, entry.name);
    const relPath = relative(rootDir, fullPath).replaceAll('\\', '/');
    if (relPath === 'scripts/preview-server.mjs') continue;
    files.push({ fullPath, relPath });
  }
  return files;
}

export async function publicWebSourceHash({
  sourceDir = fileURLToPath(new URL('../', import.meta.url)),
  platformLinksFile = fileURLToPath(new URL('../../assets/platform-links.json', import.meta.url)),
} = {}) {
  const files = await collectFiles(sourceDir);
  files.sort((a, b) => a.relPath.localeCompare(b.relPath));
  const hash = createHash('sha256');
  for (const file of files) {
    hash.update(file.relPath);
    hash.update('\0');
    hash.update(await readFile(file.fullPath));
    hash.update('\0');
  }
  hash.update('../assets/platform-links.json\0');
  hash.update(await readFile(platformLinksFile));
  return hash.digest('hex');
}
