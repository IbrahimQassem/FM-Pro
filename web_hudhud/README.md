# HudHud FM Public Web

The public landing page lives beside `web_admin` and reads active stations and visible station content
from Firestore. Optional account flows reuse existing Firebase callables; guest
browsing/listening remains read-only. It uses the same Firebase Web SDK environment values as the
existing admin project; no admin credentials or service-account keys are read.

The Firestore root is selected at build time:

```bash
VITE_FIRESTORE_ROOT=HudHudDev npm run dev
VITE_FIRESTORE_ROOT=HudHudOfficial npm run build
```

During local development the root defaults to `HudHudDev`. Production builds
must select `HudHudDev` or `HudHudOfficial` explicitly. The app reads
`{root}/stations/stations`, filters `isActive === true`, and never seeds or
falls back to static station data.

Firebase Hosting target `hudhud_public` is linked to the `sanadev-fm` site.
For an independently authorized release, the public renderer and Hosting assets
must be published together (see Public search rendering below). From the project
root, build with:

```bash
VITE_FIRESTORE_ROOT=HudHudOfficial npm run --prefix web_hudhud build
```

## Development checks

Use Node 22.13+ within Node 22. Run `npm test`, `npm run lint`, and
`npm run typecheck`. `npm run build` now includes the TypeScript gate; select
`VITE_FIRESTORE_ROOT=HudHudDev` for a development verification build.

`test/preview.html` is an explicit synthetic browser fixture served by Vite in
development (not included in the production entry bundle). It injects catalog
data only for UI checks; the real app never substitutes fixture stations.
`?state=empty` and `?state=error` exercise alternate states without Firebase reads.

The implementation roadmap is [the public-web development plan](../docs/roadmap/public-web-development-plan.md).

## Accounts, discovery and browser alerts

The complete three-phase development scope and remaining external checks are in
[the handoff](../docs/roadmap/public-web-development-handoff.md) and
[ADR 0004](../docs/decisions/0004-public-web-accounts-and-discovery.md).

Station URLs use `?station=<canonical ID>` with optional `program`/`episode` IDs.
The player remains shared across internal navigation. Browser favorites/history
are independent of account follows. Account navigation loads email/password Auth
with session persistence; verification/profile/follow/deletion use existing
server callables in the explicitly selected root. Auth deletion spans both roots.

Browser push needs the public `VITE_FIREBASE_VAPID_KEY` in the existing build
configuration and an HTTPS supported browser, plus the existing backend functions
and provider/authorized-domain configuration. No permission prompt runs at startup.
A new station follow has alerts off; opt into the browser and then each station.
Normal sign-out waits for device cleanup. The service worker is bundled through
Vite's worker entry and deployed only as part of an independently authorized site
publication. No CDN script dependency or raw token persistence was added.

Firebase's official [web client setup](https://firebase.google.com/docs/cloud-messaging/web/get-started)
and [message handling](https://firebase.google.com/docs/cloud-messaging/web/receive-messages)
describe VAPID, service-worker and supported-browser prerequisites. A successful
build does not prove device receipt.

The fixture also supports `state=guest`, `unverified`, `disabled`, `write-error`,
`content-error`, `offline`, and `race`. Account/content behavior is explicitly
injected and entirely synthetic. The race fixture completes an older empty
catalog after a newer populated catalog. It never replaces real production reads.

## App theme and assets

`styles.css` mirrors the brand colors in `lib/core/theme/app_colors.dart` and the
card/input/chip radii in `lib/core/theme/app_theme.dart`. Keep these tokens aligned
when the app brand changes. The existing Arabic font and RTL navigation remain.

`public/assets/images` contains copies of the app assets. The site uses the app
icon for branding and the favicon, the onboarding mascot for the welcome section,
and the search/favorites/offline/default-avatar mascots in their matching states.
Keep the web copies synchronized with the source files in `assets/images`;
decorative images supplement readable text and stay outside player controls.

## Google sign-in and account profiles

Open **حسابي ومحطاتي** to use Google or the separate email login, registration and
password-reset views. The listener card opens **إدارة بيانات الحساب**, with
verification status, provider badges and a profile editor for names, four app
mascots, or camera/file photos. Cancel discards the draft. Photos are processed
in memory and uploaded only on Save through the existing profile callable.

Firebase Auth must have Google enabled and the site's hostname authorized. Local
`localhost`/`127.0.0.1` domains also need authorization for real OAuth testing.
See [Firebase's Google sign-in setup](https://firebase.google.com/docs/auth/web/google-signin).
This change does not modify provider/hosting configuration or publish the site.
Browser session persistence and server email verification remain unchanged.

Google-only deletion opens a Google reauthentication popup before cleaning up
browser alerts and calling the existing deletion endpoint. Password accounts
retain password reauthentication. Failure keeps the account available to retry.

The local fixture adds `state=google`, `google-cancel`, `google-blocked`,
`google-conflict`, `missing-email` and `profile-error` (append `#account`).
`state=guest#account` simulates successful Google login and profile editing.
These fixtures never sign in real users or upload to Firebase. The repository
tests compile the real TypeScript against isolated SDK stubs using Node VM modules;
`npm test` enables the required test-only Node flag. Real Google consent,
camera capture on a device and server photo round trips remain live smoke checks.

## Public search rendering

The public site uses a small request-time renderer alongside the existing React
app, bundled by Vite into `functions/public-web/`. `npm run build` produces both
that bundle/template and the matching `dist/` assets. The HTML template is moved
out of `dist/`: a static index there would take precedence over Hosting rewrites.
`npm start` previews the packaged renderer and assets on `127.0.0.1:4175`.
`npm run dev` also renders public documents; `/test/` remains explicitly synthetic.

The `hudhudPublic` HTTP function handles home, existing `?station=ID` URLs,
reference-backed `?city=CODE` pages, `/robots.txt`, `/sitemap.xml` and unknown
paths. It uses anonymous Firestore REST reads subject to Rules, with pagination
(up to 20 pages of 300 documents per collection) and an eight-second request
deadline. Exceeding either limit returns 503 rather than a partial sitemap. It never uses Admin credentials or reads
accounts. Only mapped active stations without deletion markers and active Yemen
locations with matching stations are used. The browser keeps its existing shared
player and account flows; city links now also preserve a reloadable URL.

There is no saved catalog snapshot or cache: every document/sitemap request reads
the selected root afresh and returns `Cache-Control: no-store`. Removal or
unpublication disappears on the next successful request; unknown/removed
stations, cities and paths return 404/noindex. Station source failure returns 503/noindex
with Retry-After, without serving a last-known catalog. Location failure keeps
home/station browsing available without city links; city documents and the sitemap
return 503 until locations recover. This favors removal
correctness over cache cost; monitor read volume, latency and function capacity
before considering a bounded cache with tested invalidation. React reuses a valid
embedded catalog (including empty results) without fetching either list again.
If only locations failed, React retries locations without rereading stations; if
the catalog is missing, malformed, or unavailable, it uses the normal client load.
Client station-load failure is visible; no fake catalog replaces the source.

All canonical, social and sitemap URLs use `https://www.hudhudfm.com`. Existing
station/program/episode links keep working locally. Program/episode selections
are noindex and canonicalize to their station; distinct episode pages are deferred
until there is a separately reviewed content/rendering contract. Account views
remain optional client UI and are never rendered into public HTML. Public
structured data contains only visible station facts or the visible catalog list.
Development-root HTML sends noindex headers/tags and omits the sitemap declaration.

Googlebot and OAI-SearchBot access is explicit. GPTBot and Google-Extended policy
is unchanged (no new training-specific directives); search access is independent
of training choices. There is no llms.txt or promise of indexing/ranking. References:
[Google AI features](https://developers.google.com/search/docs/appearance/ai-features),
[Google AI optimization guide](https://developers.google.com/search/docs/fundamentals/ai-optimization-guide),
[OpenAI crawlers](https://developers.openai.com/api/docs/bots),
[Firestore REST authorization](https://firebase.google.com/docs/firestore/use-rest-api).

### Future publication checks (not performed by local verification)

The previous Hosting-only static deployment is insufficient. After separate
release authorization, rebuild with `VITE_FIRESTORE_ROOT=HudHudOfficial`; publish
the `hudhudPublic` function and `hudhud_public` Hosting resources together. The
public Hosting rewrite uses `pinTag` to bind each new Hosting version to its
renderer revision; see [Firebase function rewrites](https://firebase.google.com/docs/hosting/functions).

Before publishing, record the live public Hosting release and version IDs, and
verify the matching `hudhudPublic` Cloud Run revision is available. Roll back to
the recorded public Hosting release. If its rewrite is pinned, verify the tag
still points to the recorded revision. Pinning is not retroactive: if the
recorded release is unpinned, restore the recorded renderer's Cloud Run traffic
as well. Verify that the restored HTML references assets served by that Hosting
release. Do not proceed with publication if either restoration path is unverified.
The public predeploy guard rejects a development build or static index that would
bypass rendering. The deployed function also refuses a development-root bundle.
Do not deploy other functions with an unverified public renderer artifact.

Confirm Functions billing/IAM/invoker access, public Rules and REST availability,
initial HTML, content types, real 404/503 status, and matching assets through
Hosting before release. Keep the existing bare-domain to www redirect; separately
verify HTTP and Firebase-domain redirects preserve paths/query parameters and any
CDN/WAF permits Google's and OpenAI's published search crawlers. No DNS/domain
change or Search Console submission is part of this implementation. After release,
validate structured data, inspect representative URLs in Search Console, submit
the sitemap if authorized and monitor indexing/removals. Local tests do not prove
production infrastructure behavior or search inclusion.
