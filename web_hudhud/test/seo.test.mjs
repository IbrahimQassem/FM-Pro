import test from 'node:test';
import { runInNewContext } from 'node:vm';
import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';
import { catalogRecovery, pageModel, parseCatalogBootstrap, publicCities, stationCanonical, cityCanonical, metadataHtml } from '../lib/seo.ts';
import { isWorkingStream, resolveStreamHealthState, stationFromSnapshot } from '../lib/stations.ts';
import { publicResponse, renderPage, sitemap, robots } from '../server/render.ts';
import { catalogReader } from '../server/catalog.ts';
const station = stationFromSnapshot({ id: 'test & station', data: () => ({ name: 'محطة اختبار', description: 'وصف عام للاختبار', isActive: true, countryCode: 'YE', countryNameAr: 'اليمن', cityCode: 'aden', cityNameAr: 'عدن' }) });
const catalog = { stations: [station], cities: [{ code: 'aden', name: 'عدن' }] };
const template = '<html lang="ar" dir="rtl"><head><!--public-head--></head><body><div id="root"></div></body></html>';
const url = path => new URL(path, 'https://unpreferred.example');
test('stable canonical and complete metadata for home, station and city; episodes excluded', () => {
  const home = pageModel(url('/?utm_source=test'), catalog);
  assert.equal(home.canonical, 'https://www.hudhudfm.com/');
  const path = '/?station=test+%26+station';
  const stationPage = pageModel(url(path), catalog);
  assert.equal(stationPage.canonical, stationCanonical(station.id));
  assert.equal(pageModel(url(path), { stations: [], cities: [] }, 'loading').canonical, stationPage.canonical);
  assert.equal(stationPage.schema.name, station.name);
  assert.equal(stationPage.schema.description, station.description);
  assert.equal(pageModel(url('/?city=aden'), catalog).canonical, cityCanonical('aden'));
  for (const extra of ['&episode=e', '&program=p', '#account']) assert.equal(pageModel(url(path + extra), catalog).noindex, true);
  const html = metadataHtml(stationPage);
  for (const tag of ['og:url', 'og:image', 'og:title', 'og:description', 'twitter:card', 'application/ld+json']) assert.ok(html.includes(tag));
  assert.ok(metadataHtml(stationPage, true).includes('noindex,follow'));
});
test('initial Arabic HTML contains public facts and links; markup and JSON are escaped', () => {
  const evil = { ...station, name: '</script><script>alert(1)</script>', description: '"<&' };
  const page = renderPage(template, url('/?station=test+%26+station'), { ...catalog, stations: [evil] }, 'ready', false);
  assert.equal(page.status, 200);
  assert.ok(page.html.includes('&lt;/script&gt;'));
  assert.ok(!page.html.includes('<script>alert(1)'));
  assert.ok(page.html.includes('dir="rtl"'));
  assert.ok(page.html.includes('test+%26+station'));
  assert.ok(page.html.includes('عدن'));
  assert.ok(!page.html.includes('<!--public-head-->'));
});
const bootstrapFrom = html => parseCatalogBootstrap(html.match(/id="public-catalog">([^<]*)<\/script>/)?.[1]);

test('fresh complete server catalogs, including empty and not-found, need no browser list recovery', () => {
  for (const [path, data, status] of [['/', catalog, 200], ['/', { stations: [], cities: [] }, 200], ['/?station=removed', catalog, 404], ['/?station=test+%26+station&city=aden', catalog, 404]]) {
    const bootstrap = bootstrapFrom(renderPage(template, url(path), data, 'ready', false).html);
    assert.equal(bootstrap?.status, status);
    assert.equal(catalogRecovery(bootstrap), 'none');
    assert.equal(pageModel(url(path), bootstrap).status, status);
  }
});

test('bootstrap recovery distinguishes a location outage from a missing or invalid catalog', () => {
  const partial = { ...catalog, cities: [], citiesUnavailable: true };
  const bootstrap = bootstrapFrom(renderPage(template, url('/'), partial, 'ready', false).html);
  assert.equal(catalogRecovery(bootstrap), 'cities');
  assert.deepEqual(bootstrap.stations, catalog.stations);
  const empty = { stations: [], cities: [] };
  const unavailable = bootstrapFrom(renderPage(template, url('/'), empty, 'error', false).html);
  assert.equal(unavailable?.status, 503);
  assert.equal(catalogRecovery(unavailable), 'all');
  for (const text of [undefined, '{', 'null', '{"status":200}', JSON.stringify({ ...catalog, status: 200, stations: [null] }), JSON.stringify({ ...catalog, status: 200, cities: [{ code: 'aden' }] })]) {
    assert.equal(parseCatalogBootstrap(text), undefined);
    assert.equal(catalogRecovery(parseCatalogBootstrap(text)), 'all');
  }
});

test('HTTP status, content type, cache policy and removal lifecycle use fresh source', async () => {
  let calls = 0;
  let current = catalog;
  const reader = async () => { calls++; return current; };
  const live = await publicResponse('/?station=test+%26+station', template, reader, false);
  assert.equal(live.status, 200);
  current = { stations: [], cities: [] };
  const removed = await publicResponse('/?station=test+%26+station', template, reader, false);
  assert.equal(removed.status, 404);
  assert.match(removed.headers['X-Robots-Tag'], /noindex/);
  assert.equal(removed.headers['Cache-Control'], 'no-store');
  assert.ok(!removed.body.includes('rel="canonical"'));
  const removedBootstrap = bootstrapFrom(removed.body);
  assert.equal(removedBootstrap?.status, 404);
  assert.deepEqual(removedBootstrap.stations, []);
  assert.equal(catalogRecovery(removedBootstrap), 'none');
  assert.equal(calls, 2);
  for (const path of ['/missing', '/?station=', '/?station=..', '/?city=missing', '/?station=x&station=y', '/?station=x&city=aden']) assert.equal((await publicResponse(path, template, reader, false)).status, 404);
  const failure = await publicResponse('/', template, async () => { throw Error('unavailable'); }, false);
  assert.equal(failure.status, 503);
  assert.equal(failure.headers['Retry-After'], '60');
  const xml = await publicResponse('/sitemap.xml', template, async () => catalog, false);
  assert.match(xml.headers['Content-Type'], /application\/xml/);
  assert.ok(xml.body.startsWith('<?xml'));
  assert.ok(sitemap(current).includes('<urlset'));
  assert.ok(!sitemap(current).includes('station='));
  const robot = await publicResponse('/robots.txt', template, reader, false);
  assert.match(robot.headers['Content-Type'], /text\/plain/);
  assert.match(robots(false), /User-agent: OAI-SearchBot\nAllow: \//);
  assert.ok(!robots(false).includes('GPTBot'));
  assert.ok(!robots(false).includes('Google-Extended'));
});
test('cities require active Yemen reference and matching catalog', () => {
  const d = patch => ({ data: () => ({ isActive: true, countryCode: 'YE', cityCode: 'aden', cityNameAr: 'عدن', ...patch }) });
  assert.deepEqual(publicCities([d({}), d({})], [station]), catalog.cities);
  for (const patch of [{ isActive: false }, { countryCode: 'XX' }, { cityCode: 'missing' }, { cityNameAr: '' }]) assert.deepEqual(publicCities([d(patch)], [station]), []);
});
test('next public document and sitemap omit an unpublished station while kept stations retain their stream sources', async () => {
  let published = true;
  const document = (collection, id, fields) => ({
    name: `projects/demo/databases/(default)/documents/HudHudOfficial/${collection}/${collection}/${id}`,
    fields: Object.fromEntries(Object.entries(fields).map(([key, value]) => [
      key, typeof value === 'boolean' ? { booleanValue: value } : { stringValue: value },
    ])),
  });
  const location = { countryCode: 'YE', cityCode: 'aden', cityNameAr: 'عدن', isActive: true };
  const reader = catalogReader('demo-project', 'HudHudOfficial', async path => Response.json({
    documents: path.pathname.endsWith('/locations/locations') ? [document('locations', 'aden', location)] : [
      document('stations', 'removed', { ...location, name: 'محطة مخفية', isActive: published, streamUrl: 'https://example.invalid/removed' }),
      document('stations', 'kept', { ...location, name: 'محطة مستمرة', streamUrl: 'https://example.invalid/primary', backupStreamUrl: 'https://example.invalid/backup' }),
    ],
  }));
  const readPage = path => publicResponse(path, template, reader, false);
  assert.equal((await readPage('/?station=removed')).status, 200);
  published = false;
  const removed = await readPage('/?station=removed');
  assert.equal(removed.status, 404);
  assert.equal(removed.headers['Cache-Control'], 'no-store');
  assert.doesNotMatch(removed.body, /example\.invalid\/removed|محطة مخفية/);
  const home = await readPage('/');
  assert.doesNotMatch(home.body, /example\.invalid\/removed|محطة مخفية/);
  assert.match(home.body, /example\.invalid\/primary/);
  assert.match(home.body, /example\.invalid\/backup/);
  const xml = await readPage('/sitemap.xml');
  assert.doesNotMatch(xml.body, /station=removed/);
  assert.match(xml.body, /station=kept/);
});
test('anonymous REST reader paginates, filters inactive/deleting docs and never caches failures', async () => {
  const doc = (id, fields) => ({ name: `projects/demo/databases/(default)/documents/HudHudDev/stations/stations/${id}`, fields });
  const active = { name: { stringValue: 'اختبار' }, isActive: { booleanValue: true }, countryCode: { stringValue: 'YE' }, cityCode: { stringValue: 'aden' }, cityNameAr: { stringValue: 'عدن' } };
  const paths = [];
  const reader = catalogReader('demo-project', 'HudHudDev', async (path, options) => {
    paths.push(path.href);
    assert.equal(options.headers.Authorization, undefined);
    assert.equal(options.method, undefined);
    if (path.pathname.includes('/locations/')) return Response.json({ documents: [doc('location', active)] });
    if (path.searchParams.has('pageToken')) return Response.json({ documents: [doc('hidden', { ...active, isActive: { booleanValue: false } }), doc('deleting', { ...active, adminDeletionToken: { stringValue: 'pending' } })] });
    return Response.json({ documents: [doc('active', active)], nextPageToken: 'page2' });
  });
  assert.deepEqual((await reader()).stations.map(s => s.id), ['active']);
  assert.equal(paths.length, 3);
  assert.deepEqual((await reader()).cities, catalog.cities);
  assert.equal(paths.length, 6);
  await assert.rejects(catalogReader('demo-project', 'HudHudDev', async () => new Response('', { status: 403 }))());
  assert.throws(() => catalogReader('demo-project', 'legacy'));
});
test('REST catalog reader preserves timestampValue health metadata for SSR bootstrap reuse', async () => {
  const now = Date.parse('2026-12-02T17:00:00.000Z');
  const doc = {
    name: 'projects/demo/databases/(default)/documents/HudHudDev/stations/stations/healthy',
    fields: {
      name: { stringValue: 'محطة سليمة' },
      isActive: { booleanValue: true },
      streamUrl: { stringValue: 'https://radio.example/live' },
      healthStatus: { stringValue: 'online' },
      consecutiveFailures: { integerValue: '0' },
      lastCheckedAt: { timestampValue: '2026-12-02T16:50:00.000Z' },
    },
  };
  const reader = catalogReader('demo-project', 'HudHudDev', async path =>
    path.pathname.includes('/locations/') ? Response.json({ documents: [] }) : Response.json({ documents: [doc] }));
  const loaded = await reader();
  assert.equal(loaded.stations.length, 1);
  const bootstrap = bootstrapFrom(renderPage(template, url('/'), loaded, 'ready', false).html);
  assert.equal(catalogRecovery(bootstrap), 'none');
  assert.equal(resolveStreamHealthState(bootstrap.stations[0], now), 'available');
  assert.equal(isWorkingStream(bootstrap.stations[0], now), true);
});
test('public Hosting uses dynamic function while admin remains unchanged', async () => {
  const config = JSON.parse(await readFile(new URL('../../firebase.json', import.meta.url)));
  const publicRewrite = config.hosting.find(h => h.target === 'hudhud_public').rewrites[0].function;
  assert.equal(publicRewrite.functionId, 'hudhudPublic');
  assert.equal(publicRewrite.pinTag, true);
  assert.equal(config.hosting.find(h => h.target === 'hudhud_admin').rewrites[0].destination, '/index.html');
});
test('catalog reading has a hard page bound and a real timeout; no partial success', async () => {
  let pages = 0;
  const reader = catalogReader('demo-project', 'HudHudDev', async path => {
    if (path.pathname.includes('/locations/')) return Response.json({});
    return Response.json({ nextPageToken: String(++pages) });
  });
  await assert.rejects(reader());
  assert.equal(pages, 20);
  const slow = catalogReader('demo-project', 'HudHudDev', (_path, { signal }) => new Promise((_resolve, reject) => signal.addEventListener('abort', () => reject(signal.reason))));
  // Keep the event loop alive while AbortSignal's unref'ed deadline fires.
  const keepAlive = setInterval(() => {}, 1000);
  try {
    const response = await publicResponse('/', template, slow, false);
    assert.equal(response.status, 503);
    assert.match(response.headers['X-Robots-Tag'], /noindex/);
    assert.ok(!response.body.includes(station.name));
  } finally { clearInterval(keepAlive); }
});
test('location failure preserves stations but never publishes an incomplete city sitemap', async () => {
  const partial = { ...catalog, cities: [], citiesUnavailable: true };
  assert.equal((await publicResponse('/', template, async () => partial, false)).status, 200);
  assert.equal((await publicResponse('/?station=test+%26+station', template, async () => partial, false)).status, 200);
  for (const path of ['/?city=aden', '/sitemap.xml']) assert.equal((await publicResponse(path, template, async () => partial, false)).status, 503);
});

test('integration preserves official naming, one canonical and Firebase-host redirect routes', async () => {
  const source = await readFile(new URL('../index.html', import.meta.url), 'utf8');
  const page = renderPage(source, url('/'), catalog, 'ready', false);
  assert.match(page.html, /<title>هدهد إف إم — إذاعات اليمن كلها \.\. في مكان واحد<\/title>/);
  assert.equal((page.html.match(/rel="canonical"/g) || []).length, 1);
  assert.match(page.html, /property="og:site_name" content="هدهد إف إم"/);
  assert.equal(pageModel(url('/'), catalog).schema.name, 'هدهد إف إم — إذاعات اليمن كلها .. في مكان واحد');
  assert.ok(!page.html.includes('هدهد FM'));
  const script = source.match(/<script>([\s\S]*?)<\/script>/)[1];
  for (const hostname of ['sanadev-fm.web.app', 'sanadev-fm.firebaseapp.com', 'www.hudhudfm.com', '127.0.0.1']) {
    let destination;
    runInNewContext(script, { window: { location: { hostname, pathname: '/', search: '?station=sanaa-radio', hash: '#station-detail', replace(value) { destination = value; } } } });
    assert.equal(destination, hostname.startsWith('sanadev-fm.') ? 'https://www.hudhudfm.com/?station=sanaa-radio#station-detail' : undefined);
  }
});


test('platform shortcuts link to HudHud FM itself, Facebook and Instagram without station data', () => {
  const page = renderPage(template, url('/'), catalog, 'ready', false);
  assert.match(page.html, /aria-label="HudHud FM platform links"/);
  for (const href of ['https://www.hudhudfm.com/', 'https://www.facebook.com/HudhudFm', 'https://www.instagram.com/hudhudfm']) {
    const anchor = [...page.html.matchAll(/<a\b[^>]*>/g)].map(match => match[0]).find(tag => tag.includes(`href="${href}"`));
    assert.ok(anchor, `Missing platform shortcut: ${href}`);
    assert.match(anchor, /target="_blank"/);
    assert.match(anchor, /rel="noopener noreferrer"/);
    assert.equal(new URL(href).search, '');
  }
});
