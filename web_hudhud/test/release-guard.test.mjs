import test from 'node:test';
import assert from 'node:assert/strict';
import { mkdtemp, mkdir, rm, writeFile } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { pathToFileURL } from 'node:url';
import { publicWebSourceHash } from '../scripts/source-hash.mjs';
import { verifyPublicWebRelease } from '../scripts/verify-release.mjs';

async function setupReleaseFixture() {
  const root = await mkdtemp(join(tmpdir(), 'hudhud-release-guard-'));
  const sourceDir = join(root, 'web_hudhud');
  const distDir = join(sourceDir, 'dist');
  const publicWebDir = join(root, 'functions', 'public-web');
  const platformLinksFile = join(root, 'platform-links.json');
  await mkdir(join(distDir, 'assets'), { recursive: true });
  await mkdir(publicWebDir, { recursive: true });
  await writeFile(join(sourceDir, 'main.tsx'), 'export const app = 1;\n');
  await writeFile(platformLinksFile, '[]\n');
  const sourceHash = await publicWebSourceHash({ sourceDir, platformLinksFile });
  await writeFile(join(publicWebDir, 'build.json'), JSON.stringify({ root: 'HudHudOfficial', sourceHash }));
  await writeFile(join(publicWebDir, 'renderer.mjs'), 'export const render = () => {};\n');
  await writeFile(join(publicWebDir, 'index.html'), '<script src="/assets/app.js"></script><div id="root"></div>');
  await writeFile(join(distDir, 'assets', 'app.js'), 'console.log(1);\n');
  return { root, sourceDir, distDir, publicWebDir, platformLinksFile };
}

test('verifyPublicWebRelease accepts fresh HudHudOfficial artifacts and rejects stale, dev, or inconsistent builds', async () => {
  const f = await setupReleaseFixture();
  const options = () => ({
    publicWebDir: pathToFileURL(`${f.publicWebDir}/`),
    distDir: pathToFileURL(`${f.distDir}/`),
    sourceDir: f.sourceDir,
    platformLinksFile: f.platformLinksFile,
  });
  try {
    await verifyPublicWebRelease(options());

    // Wrong root fails closed.
    await writeFile(join(f.publicWebDir, 'build.json'), JSON.stringify({ root: 'HudHudDev', sourceHash: 'ignored' }));
    await assert.rejects(verifyPublicWebRelease(options()), /HudHudOfficial/);

    // Missing or stale sourceHash fails closed when source changes.
    const hash = await publicWebSourceHash({ sourceDir: f.sourceDir, platformLinksFile: f.platformLinksFile });
    await writeFile(join(f.publicWebDir, 'build.json'), JSON.stringify({ root: 'HudHudOfficial', sourceHash: hash }));
    await writeFile(join(f.sourceDir, 'main.tsx'), 'export const app = 2;\n');
    await assert.rejects(verifyPublicWebRelease(options()), /stale/);

    // Restore hash and check static index.html rejection.
    const nextHash = await publicWebSourceHash({ sourceDir: f.sourceDir, platformLinksFile: f.platformLinksFile });
    await writeFile(join(f.publicWebDir, 'build.json'), JSON.stringify({ root: 'HudHudOfficial', sourceHash: nextHash }));
    await writeFile(join(f.distDir, 'index.html'), '<html></html>');
    await assert.rejects(verifyPublicWebRelease(options()), /Static index\.html/);

    // Remove static index.html and verify missing referenced asset fails.
    await rm(join(f.distDir, 'index.html'));
    await rm(join(f.distDir, 'assets', 'app.js'));
    await assert.rejects(verifyPublicWebRelease(options()));
  } finally {
    await rm(f.root, { recursive: true, force: true });
  }
});
