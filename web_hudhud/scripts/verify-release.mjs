// Read-only guard, invoked only by a separately authorized Hosting/Functions publication.
import { readFile, access } from 'node:fs/promises';
import { fileURLToPath, pathToFileURL } from 'node:url';
import { publicWebSourceHash } from './source-hash.mjs';

export async function verifyPublicWebRelease({
  publicWebDir = new URL('../../functions/public-web/', import.meta.url),
  distDir = new URL('../dist/', import.meta.url),
  sourceDir = fileURLToPath(new URL('../', import.meta.url)),
  platformLinksFile = fileURLToPath(new URL('../../assets/platform-links.json', import.meta.url)),
} = {}) {
  const manifest = JSON.parse(await readFile(new URL('build.json', publicWebDir), 'utf8'));
  if (manifest.root !== 'HudHudOfficial') {
    throw new Error('Rebuild public web explicitly with VITE_FIRESTORE_ROOT=HudHudOfficial before publication.');
  }
  const expectedHash = await publicWebSourceHash({ sourceDir, platformLinksFile });
  if (typeof manifest.sourceHash !== 'string' || manifest.sourceHash !== expectedHash) {
    throw new Error('Public web build artifacts are stale; rebuild explicitly with VITE_FIRESTORE_ROOT=HudHudOfficial before publication.');
  }
  await access(new URL('renderer.mjs', publicWebDir));
  const template = await readFile(new URL('index.html', publicWebDir), 'utf8');
  for (const [, path] of template.matchAll(/(?:src|href)="(\/assets\/[^"?]+)"/g)) {
    await access(new URL(path.replace(/^\//, ''), distDir));
  }
  let hasStaticIndex = true;
  try {
    await access(new URL('index.html', distDir));
  } catch {
    hasStaticIndex = false;
  }
  if (hasStaticIndex) {
    throw new Error('Static index.html would bypass public rendering; rebuild the public web.');
  }
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  await verifyPublicWebRelease();
}
