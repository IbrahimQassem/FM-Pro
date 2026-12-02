# HudHud FM v3.3.0

App version: **3.3.0+38**  
Target Environment: **FIRESTORE_ROOT=HudHudOfficial**  
Release Bundle: `hudhud-fm-v3.3.0-b38-release.aab`

---

## Highlights & Major Improvements

### 1. Network & Mobile Data Conservation
Addressing user feedback regarding high data consumption when streaming and browsing:
- **Live Stream Zero-Leak Pause:**  
  Previously, native media engines (ExoPlayer on Android / AVPlayer on iOS) continued to buffer live TCP/HLS streams even when playback was paused, consuming tens to hundreds of megabytes in the background. The audio player datasource now stops the underlying network socket immediately on pause while preserving UI state, miniplayer controls, and station metadata. Playback seamlessly re-attaches to the live edge upon resume with zero wasted background bytes.
- **On-Demand Episode Audio Caching:**  
  On-demand program episodes and podcasts now utilize cached audio sources (`LockCachingAudioSource`), allowing audio segments to be cached to local storage. Seeking, replaying, or resuming an episode avoids re-downloading previously streamed audio data over mobile networks.
- **Bounded Image Asset Loading:**  
  Hard memory and disk bounds (`memCacheWidth`, `memCacheHeight`, `maxWidthDiskCache`, `maxHeightDiskCache`) have been applied to all remote images across the application:
  - Station list cards (220×220 mem / 300×300 disk)
  - Hero banner carousels (1080 mem / 1080 disk)
  - Floating miniplayer (150×150 mem / 200×200 disk)
  - Full-screen Now Playing modal sheet (600×600 mem / 800×800 disk)
  - Station details header & avatars (300×300 mem / 400×400 disk)
  - Programs tab thumbnails (250×250 mem / 350×350 disk)
  - Program details header (320×320 mem / 450×450 disk)
  - User mascot avatars (200×200 mem / 250×250 disk)
- **Home & Public Web Read Optimization:**
  Removed redundant user profile re-reads during Home startup refresh, and reused the SSR `#public-catalog` payload on the public web with `pinTag` release binding.

### 2. Web Admin Enhancements
- Super Admin privilege assignment workflow for verified accounts.
- Search indexing support for querying users directly by email address.

---

## Technical & Pre-Release Verification

- **Target SDK Compliance:** Enforces `targetSdkVersion 36` in compliance with Google Play requirements.
- **Manifest Intent Queries:** Validated Android 11+ `<queries>` element structure (single scheme per intent filter to prevent Google Play error 6003).
- **Automated Test Suite:**
  - Flutter test suite: 400 tests passed, 0 failed.
  - Web Admin test suite: 116 tests passed, 0 failed.
  - Static analysis (`flutter analyze`): 0 issues found.
