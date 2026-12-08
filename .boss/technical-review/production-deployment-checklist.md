# HudHud FM — Production Deployment Checklist & Rollback Plan
**Version:** 3.3.0 (Build 38)
**Target Firebase Project:** `sanadev-fm`
**Hosting Targets:**
- Web Admin: `hudhud_admin` (`https://hudhud-fm-admin-sanadev.web.app`)
- Web Listener: `hudhud_public` (`https://sanadev-fm.web.app`)
**Status:** **ALL CLOUD PRODUCTION SUBSYSTEMS DEPLOYED & SMOKE-VERIFIED ON SANADEV-FM**

---

## 1. Strict Policy & Human Approval Boundaries

> [!NOTE]
> **FULL CLOUD DEPLOYMENT COMPLETE:** Under user authorization (`publish all`), Stages 1 through 4 have been executed sequentially and verified live on production project `sanadev-fm`.

The deployment sequence followed the strictly linear architectural order:

```mermaid
flowchart TD
    A["Pre-Flight Verification & Dry Run"] -->|Executed & Verified| B["1. Deploy Firestore Rules & Indexes"]
    B -->|Executed & Verified| C["2. Deploy Cloud Functions (32 Functions)"]
    C -->|Executed & Verified| D["3. Deploy Web Admin Hosting (hudhud_admin)"]
    D -->|Executed & Verified| E["4. Deploy Web Public Listener Hosting (hudhud_public)"]
    E -->|Ready for Sign-Off| F["5. Build & Submit Mobile Apps"]
    
    style A fill:#e1f5fe,stroke:#0288d1
    style B fill:#e8f5e9,stroke:#388e3c
    style C fill:#e8f5e9,stroke:#388e3c
    style D fill:#e8f5e9,stroke:#388e3c
    style E fill:#e8f5e9,stroke:#388e3c
    style F fill:#ede7f6,stroke:#512da8
```

---

## 2. Pre-Deployment Prerequisites & CLI Environment Audit

- [x] **Base commit & Phase 1 remediations verified:** Built and deployed from `hudhud_fm` base `6449ad7` with local Phase 1 `web_admin` (C03/B11 bounded queries/export, R10 email privacy) and `web_hudhud`/`firebase.json` release-freshness predeploy guard fixes (working tree contains these uncommitted changes).
- [x] **Automated test & lint verification:** `functions` (`415/415` tests + `node --check`), `web_admin` (`116` unit tests passed, `25` emulator tests skipped + `oxlint` `0` warnings/`0` errors), `web_hudhud` (`89/89` tests + `tsc --noEmit` + `oxlint` `0` warnings/`0` errors), `./tool/verify-governance.sh`, and `node web_hudhud/scripts/verify-release.mjs` all passed. Local Firebase Emulator suites (`emulators:*`) were not re-run due to missing Java 21+ on host `PATH`.
- [x] **Firebase CLI authenticated session:** Verified active account `abrahimsharah99@gmail.com`.
- [x] **Active Firebase project:** Verified `sanadev-fm`.
- [x] **Hosting targets configured:** `hudhud_admin` -> `hudhud-fm-admin-sanadev`, `hudhud_public` -> `sanadev-fm` (with `pinTag: true` on `hudhudPublic`).
- [x] **Explicit Human Authorization Granted:** Executed under user confirmation (`confirmed u run`).

---

## 3. Staged Deployment Procedure & Live Execution Results

### Stage 1: Firestore Security Rules, Compound Indexes & Storage Rules
**Status:** **DEPLOYED & VERIFIED LIVE ON `sanadev-fm`**
**Execution Timestamp:** 2026-12-08 21:45 UTC (`2026-12-09 00:45 +03:00`)
**Deployed Artifacts:**
- `firestore.rules`: Security Rules compiled and released.
- `firestore.indexes.json`: Composite indexes and collection-group field overrides deployed.
- `storage.rules`: Storage rules compiled and released.

#### Live Verification Results:
- **Unauthenticated Fail-Closed Check:** REST GET `HudHudOfficial/stationPrivate/stations/nonexistent-smoke-check` returned HTTP `403`.

---

### Stage 2 & Stage 4: Cloud Functions + Paired Web Public Listener Deployment (`functions` + `hudhud_public`)
**Status:** **DEPLOYED & VERIFIED LIVE ON `sanadev-fm`**
**Hosting URL:** [`https://sanadev-fm.web.app`](https://sanadev-fm.web.app)
**Execution Timestamp:** 2026-12-08 21:51 UTC (`2026-12-09 00:51 +03:00`)
**Deployed Functions (32 Functions Total):**
- **Callables:** `adminSaveContent`, `adminDeleteContent`, `adminReviewReport`, `adminGetUserCount`, `adminUploadImage`, `adminAssignStationAccess`, `adminBroadcastNotification`, `adminMigrateLegacyUsers`, `adminSetUserPassword`, `adminToggleUserDisabled`, `advertisingAdmin`, `deleteAccountData`, `ensureAccountProfile`, `requestEmailVerificationCode`, `setStationSubscription`, `unregisterStationAlertDevice`, `verifyEmailCode`, `updateAccountProfile`.
- **Background Triggers & Schedulers:** `checkStationsStreamHealth`, `cleanupAdDeliveries`, `cleanupProfileImages`, `cleanupUnverifiedAccounts`, `countEpisodeComments`, `deliverEpisodeAlerts`, `ingestPodcastFeeds`, `moderateEpisodeComment`, `notifyUpcomingPrograms`, `queuePublishedEpisodeAlert`, `recordAdEvent`, `registerStationAlertDevice`, `serveAds`.
- **Public SSR Web Engine:** `hudhudPublic` (`https://hudhudpublic-dxqezok6za-uc.a.run.app`, pinned via `pinTag: true` on `hudhud_public`).
**Deployed Artifacts:** Client bundle (`web_hudhud/dist`) + SSR renderer (`functions/public-web/`) built with `VITE_FIRESTORE_ROOT=HudHudOfficial`. Both `functions` and `hosting[hudhud_public]` predeploy `verify-release.mjs` guards passed.
**Live Verification Results:**
- `GET https://sanadev-fm.web.app/` -> HTTP `200`, `Cache-Control: no-store`, `#public-catalog` present, all 4 referenced `/assets/*` resources returned HTTP `200`.
- `GET https://sanadev-fm.web.app/?station=nonexistent-smoke-check` -> HTTP `404`, `Cache-Control: no-store`, `X-Robots-Tag: noindex, follow`.

---

### Stage 3: Web Admin Deployment (`hudhud_admin`)
**Status:** **DEPLOYED & VERIFIED LIVE ON `sanadev-fm`**
**Hosting URL:** [`https://hudhud-fm-admin-sanadev.web.app`](https://hudhud-fm-admin-sanadev.web.app)
**HTTP Response:** `HTTP 200`
**Execution Timestamp:** 2026-12-08 21:52 UTC (`2026-12-09 00:52 +03:00`)
**Deployed Artifacts:** Production bundle (`web_admin/dist`) built with `VITE_FIRESTORE_ROOT=HudHudOfficial` (Vite 8.2.2).

---

### Stage 5: Mobile App Store Releases (Flutter)
**Status:** **READY FOR BUILD & SUBMISSION (Awaiting Store Sign-Off)**  
**Prerequisites:** Flutter static analysis clean (0 issues); 397/397 unit & widget tests passed.

1. **Android App Bundle Build Command:**
   ```bash
   flutter build appbundle --release --dart-define=FIRESTORE_ROOT=HudHudOfficial
   ```
2. **iOS IPA Build Command:**
   ```bash
   flutter build ipa --release --dart-define=FIRESTORE_ROOT=HudHudOfficial
   ```
3. **Post-Stage 5 Verification:**
   - Install build on physical test devices (Android 14+ and iOS 17+).
   - Test audio streaming on cellular & Wi-Fi.
   - Test sleep timer completion and episode completion replay.
   - Test push notification reception.

---

## 4. Post-Deployment Monitoring & Metrics

Following full deployment, monitor the following for 48 hours:
- **Firebase Authentication:** Check rate of email verification completions and registration errors.
- **Cloud Firestore Metrics:** Monitor read/write operations; verify read volumes do not exhibit spikes indicative of unpaginated scans.
- **Cloud Functions Metrics:** Execution counts, error rates, and memory usage for `streamHealth` and `adminSaveContent`.
- **Google Cloud Error Reporting:** Verify 0 unhandled exceptions reported from `sanadev-fm`.
