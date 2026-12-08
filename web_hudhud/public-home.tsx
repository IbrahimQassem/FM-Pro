import { PlatformLinks } from './platform-links';
import { filterDiscoveryStations } from './lib/discovery';
import { lazy, Suspense, useCallback, useEffect, useMemo, useRef, useState } from 'react';
import {
  ArrowLeft,
  ChevronLeft,
  CircleAlert,
  Headphones,
  MapPin,
  Menu,
  Pause,
  Play,
  Radio,
  RefreshCw,
  Search,
  Sparkles,
  Star,
  Volume2,
  X,
} from 'lucide-react';
import { readIds, toggleId, stationHref, validId, type Episode } from './lib/discovery';
import { SponsoredPlacement } from './sponsored-placement';
import { AppCtaSection, GooglePlayButton, GooglePlayIcon, GOOGLE_PLAY_URL } from './app-cta';
import { FeatureBoundary } from './feature-boundary';
import type { AccountPort } from './account-panel';
import type { loadStationContent, loadProgramsPage, loadEpisodesPage } from './lib/content-repository';
const StationDetail = lazy(() => import('./station-detail').then(module => ({ default: module.StationDetail })));
const AccountPanel = lazy(() => import('./account-panel').then(module => ({ default: module.AccountPanel })));
const loadPublicStations = () => import('./lib/station-repository').then(module => module.loadPublicStations());
import { RadioPlayer, isHttpUrl, type PlaybackState } from '@/lib/radio-player';
import { recentStation, resolveStreamHealthState, nextStreamHealthChange, streamHealthLabels, type Station } from '@/lib/stations';

import { catalogRecovery, cityHref, pageModel, updateMetadata, type CatalogBootstrap, type City } from './lib/seo';
import { firestoreRoot } from './lib/firestore-environment';
const loadCities = (stations: Station[]) => import('./lib/city-repository').then(module => module.loadPublicCities(stations));

type LoadState = 'loading' | 'ready' | 'error';
type ListeningEntry = { stationId: string; playedAt: string };

const HISTORY_STORAGE_KEY = 'hudhud.listeningHistory';
const LAST_STATION_STORAGE_KEY = 'hudhud.lastPlayedStationId';

function initials(name: string): string {
  return Array.from(name.trim())[0]?.toLocaleUpperCase('ar') || 'ه';
}

function readListeningHistory(): ListeningEntry[] {
  try {
    const parsed: unknown = JSON.parse(localStorage.getItem(HISTORY_STORAGE_KEY) || '[]');
    if (!Array.isArray(parsed)) return [];
    return parsed.filter((entry): entry is ListeningEntry => (
      typeof entry === 'object' && entry !== null &&
      validId((entry as ListeningEntry).stationId) &&
      typeof (entry as ListeningEntry).playedAt === 'string'
    )).slice(0, 30);
  } catch {
    return [];
  }
}

function rememberSuccessfulPlay(stationId: string, previous: ListeningEntry[]): ListeningEntry[] {
  const next = [
    { stationId, playedAt: new Date().toISOString() },
    ...previous.filter((entry) => entry.stationId !== stationId),
  ].slice(0, 30);
  try {
    localStorage.setItem(LAST_STATION_STORAGE_KEY, stationId);
    localStorage.setItem(HISTORY_STORAGE_KEY, JSON.stringify(next));
  } catch {
    // Local storage can be disabled; playback should still work.
  }
  return next;
}

export function PublicHome({ loadCatalog = loadPublicStations, loadContent, loadPrograms, loadEpisodes, createAccount, initialCatalog, loadCityCatalog = loadCities, publicPath = location.pathname }: { publicPath?: string; loadCityCatalog?: typeof loadCities; initialCatalog?: CatalogBootstrap; loadCatalog?: () => Promise<Station[]>; loadContent?: typeof loadStationContent; loadPrograms?: typeof loadProgramsPage; loadEpisodes?: typeof loadEpisodesPage; createAccount?: () => AccountPort } = {}) {
  const [route, setRoute] = useState(() => location.search + location.hash);
  const [accountOpened, setAccountOpened] = useState(() => location.hash === '#account');
  const params = new URLSearchParams(route.split('#')[0]);
  const detailId = params.get('station');
  const [favorites, setFavorites] = useState(() => { try { return readIds(localStorage, 'hudhud.localFavorites'); } catch { return []; } });
  const [library, setLibrary] = useState<'all' | 'favorites' | 'recent'>('all');
  const [storageMessage, setStorageMessage] = useState('');
  const [episodeMedia, setEpisodeMedia] = useState<Station | null>(null);
  const episodeOwner = useRef<string | null>(null);
  useEffect(() => { const update = () => { setRoute(location.search + location.hash); if (location.hash === '#account') setAccountOpened(true); }; window.addEventListener('popstate', update); window.addEventListener('hashchange', update); return () => { window.removeEventListener('popstate', update); window.removeEventListener('hashchange', update); }; }, []);
  function toggleFavorite(id: string) { const next = toggleId(favorites, id); setFavorites(next); try { localStorage.setItem('hudhud.localFavorites', JSON.stringify(next)); } catch { setStorageMessage('تعذر الحفظ على هذا المتصفح؛ المفضلة متاحة لهذه الجلسة فقط.'); } }
  function clearHistory() { setHistory([]); try { localStorage.removeItem(HISTORY_STORAGE_KEY); localStorage.removeItem(LAST_STATION_STORAGE_KEY); setStorageMessage('تم مسح سجل الاستماع من هذا المتصفح.'); } catch { setStorageMessage('تم مسح العرض؛ تعذر تعديل تخزين المتصفح.'); } }
  const [stations, setStations] = useState<Station[]>(initialCatalog?.stations || []);
  const [loadState, setLoadState] = useState<LoadState>(initialCatalog ? (initialCatalog.status === 503 ? 'error' : 'ready') : 'loading');
  const [loadError, setLoadError] = useState('');
  const [searchQuery, setSearchQuery] = useState('');
  const [workingOnly, setWorkingOnly] = useState(false);
  const [healthNow, setHealthNow] = useState(() => Date.now());
  const selectedCity = params.get('city') || 'all';
  const [cities, setCities] = useState<City[]>(initialCatalog?.cities || []);
  const [cityError, setCityError] = useState(initialCatalog?.citiesUnavailable || false);
  function setSelectedCity(code: string) { const href = code === 'all' ? '?#stations' : cityHref(code); window.history.pushState(null, '', href); setRoute(location.search + location.hash); }
  const [history, setHistory] = useState<ListeningEntry[]>(readListeningHistory);
  const [playback, setPlayback] = useState<PlaybackState>({ stationId: null, status: 'idle' });
  const currentStationId = playback.stationId;
  const isPlaying = playback.status === 'playing';
  const playerError = playback.status === 'error' ? 'البث غير متاح حالياً. حاول مرة أخرى.' : '';
  const player = useRef<RadioPlayer | null>(null);
  const loadEpoch = useRef(0);
  const menuButton = useRef<HTMLButtonElement | null>(null);
  const [mobileMenuOpen, setMobileMenuOpen] = useState(false);
  useEffect(() => {
    const controller = new RadioPlayer(() => new Audio(), setPlayback,
      (id) => setHistory(previous => rememberSuccessfulPlay(episodeOwner.current || id, previous)));
    player.current = controller;
    return () => { controller.dispose(); player.current = null; };
  }, []);

  const loadStations = useCallback(async () => {
    const epoch = ++loadEpoch.current;
    setLoadState(previous => previous === 'ready' ? previous : 'loading');
    setLoadError('');
    try {
      const activeStations = await loadCatalog();
      if (epoch !== loadEpoch.current) return;
      try { const nextCities = await loadCityCatalog(activeStations); if (epoch !== loadEpoch.current) return; setCities(nextCities); setCityError(false); } catch { if (epoch !== loadEpoch.current) return; setCities([]); setCityError(true); }
      setStations(activeStations);
      setHealthNow(Date.now());
      setLoadState('ready');
    } catch {
      if (epoch !== loadEpoch.current) return;
      setLoadState('error');
      setLoadError('تعذر تحميل المحطات الآن. تحقق من الاتصال وحاول مرة أخرى.');
    }
  }, [loadCatalog, loadCityCatalog]);

  useEffect(() => {
    const recovery = catalogRecovery(initialCatalog);
    if (publicPath !== '/' || recovery === 'none') return;
    if (recovery === 'cities' && initialCatalog) {
      // The server already loaded the stations; only the location source failed.
      const epoch = ++loadEpoch.current;
      void loadCityCatalog(initialCatalog.stations).then(nextCities => {
        if (epoch !== loadEpoch.current) return;
        setCities(nextCities);
        setCityError(false);
      }, () => { /* Keep the server's city-unavailable state. */ });
    } else {
      void loadStations();
    }
    return () => { loadEpoch.current++; };
  }, [initialCatalog, loadCityCatalog, loadStations, publicPath]);

  const featuredStations = useMemo(
    () => stations.filter((station) => station.isFeatured),
    [stations],
  );
  const cityOptions = cities.map(city => [city.code, city.name]);
  const filteredStations = useMemo(() => filterDiscoveryStations(stations, {
    search: searchQuery, city: selectedCity, library, favorites, history, workingOnly, now: healthNow,
  }), [searchQuery, selectedCity, stations, library, favorites, history, workingOnly, healthNow]);
  useEffect(() => {
    const now = Date.now();
    const deadlines = stations.map(station => nextStreamHealthChange(station, now)).filter((value): value is number => value !== null);
    const delay = deadlines.length ? Math.min(86400000, Math.max(1, Math.min(...deadlines) - now)) : null;
    const refresh = () => setHealthNow(Date.now());
    const visible = () => { if (document.visibilityState === 'visible') refresh(); };
    const timer = delay === null ? null : window.setTimeout(refresh, delay);
    window.addEventListener('focus', refresh);
    document.addEventListener('visibilitychange', visible);
    return () => {
      if (timer !== null) window.clearTimeout(timer);
      window.removeEventListener('focus', refresh);
      document.removeEventListener('visibilitychange', visible);
    };
  }, [workingOnly, stations, healthNow]);
  const liveCount = stations.filter((station) => station.isLive).length;
  const currentStation = episodeMedia?.id === currentStationId ? episodeMedia : stations.find((station) => station.id === currentStationId) || null;
  const detailStation = validId(detailId) ? stations.find(station => station.id === detailId) : null;
  const pageUrl = new URL(location.href);
  pageUrl.pathname = publicPath;
  const seoPage = pageModel(pageUrl, { stations, cities }, cityError && params.has('city') ? 'error' : loadState);
  useEffect(() => {
    // Keep server route metadata while refreshing instead of briefly canonicalizing home.
    if (loadState === 'loading') return;
    const currentUrl = new URL(location.href); currentUrl.pathname = publicPath;
    updateMetadata(pageModel(currentUrl, { stations, cities }, cityError && new URLSearchParams(location.search).has('city') ? 'error' : loadState), firestoreRoot !== 'HudHudOfficial');
  }, [stations, cities, cityError, loadState, route, publicPath]);
  useEffect(() => {
    if (loadState === 'ready' && currentStationId && (!currentStation || (episodeOwner.current && !stations.some(s => s.id === episodeOwner.current)))) player.current?.stop();
  }, [loadState, currentStationId, currentStation, stations]);
  const recommendation = useMemo(() => recentStation(stations, history), [history, stations]);

  const emptyLibrary = !workingOnly && !searchQuery.trim() && selectedCity === 'all' ? library : 'all';

  function playStation(station: Station) { episodeOwner.current = null; setEpisodeMedia(null); player.current?.select(station); }
  function playEpisode(episode: Episode) { const station = stations.find(s => s.id === episode.stationId); if (!station) return; const media = { ...station, id: `episode:${episode.id}`, resume: true, name: `${episode.title} · ${station.name}`, streamUrl: episode.audioUrl, backupStreamUrl: '' }; episodeOwner.current = station.id; setEpisodeMedia(media); player.current?.select(media); }
  function stopPlayback() { player.current?.stop(); }

  if (publicPath !== '/') return <main className="content-section" dir="rtl"><h1>الصفحة غير متاحة</h1><a href="/">كل المحطات</a></main>;

  return (
    <div className="public-site" dir="rtl" onClick={event => { const anchor = (event.target as Element).closest('a'); if (!anchor || event.defaultPrevented || event.ctrlKey || event.metaKey || event.shiftKey || event.altKey || event.button !== 0) return; const href = new URL(anchor.href); if (href.origin === location.origin && href.pathname === location.pathname && anchor.getAttribute('href')?.startsWith('?')) { event.preventDefault(); window.history.pushState(null, '', href); setRoute(href.search + href.hash); requestAnimationFrame(() => document.getElementById(href.hash.slice(1) || 'top')?.scrollIntoView()); } }} onKeyDown={(event) => { if (event.key === 'Escape' && mobileMenuOpen) { setMobileMenuOpen(false); menuButton.current?.focus(); } }}>
      <header className="site-header">
        <a className="brand" href="?#top" aria-label="هدهد إف إم، الصفحة الرئيسية">
          <span className="brand-mark"><img src="/assets/images/branding/app_icon_1024.png" alt="" width={48} height={48} /></span>
          <span><strong>هدهد</strong><small>FM</small></span>
        </a>
        <nav id="public-navigation" className={mobileMenuOpen ? 'site-nav is-open' : 'site-nav'} aria-label="التنقل الرئيسي">
          <a href="#featured" onClick={() => setMobileMenuOpen(false)}>المميز</a>
          <a href="#stations" onClick={() => setMobileMenuOpen(false)}>كل المحطات</a>
          <a href="#about" onClick={() => setMobileMenuOpen(false)}>عن هدهد</a><a href="#account" onClick={() => { setMobileMenuOpen(false); setAccountOpened(true); }}>حسابي ومحطاتي</a>
        </nav>
        <div className="header-actions">
          <a className="header-search" href="#stations" aria-label="ابحث عن محطة">
            <Search size={18} />
            <span>ابحث عن محطة</span>
          </a>
          <button ref={menuButton} className="menu-button" type="button" onClick={() => setMobileMenuOpen((open) => !open)} aria-controls="public-navigation" aria-expanded={mobileMenuOpen} aria-label={mobileMenuOpen ? 'إغلاق القائمة' : 'فتح القائمة'}>
            {mobileMenuOpen ? <X size={22} /> : <Menu size={22} />}
          </button>
        </div>
      </header>

      <main id="top">
        {seoPage.status === 404 ? (
          <section className="content-section"><h1>{seoPage.title}</h1><p>{seoPage.description}</p><a href="?">كل المحطات</a></section>
        ) : <>
        {seoPage.status !== 200 && !detailId && <section className="content-section"><h1>{seoPage.title}</h1><p>{seoPage.description}</p><a href="?">كل المحطات</a></section>}
        {seoPage.city && <section className="content-section"><h1>{seoPage.title}</h1><p>{seoPage.description}</p></section>}
        {detailStation && loadState === 'ready' && <FeatureBoundary><Suspense fallback={<p role="status">جارٍ تحميل تفاصيل المحطة…</p>}><StationDetail key={`${detailStation.id}:${params.get('program') || ''}:${params.get('episode') || ''}`} station={detailStation} onPlay={() => playStation(detailStation)} onEpisode={playEpisode} favorite={favorites.includes(detailStation.id)} onFavorite={() => toggleFavorite(detailStation.id)} loadContent={loadContent} loadPrograms={loadPrograms} loadEpisodes={loadEpisodes} /></Suspense></FeatureBoundary>}

        <section className="hero-section" hidden={!!detailId || params.has('city') || seoPage.status !== 200}>
          <div className="hero-copy">
            <div className="eyebrow"><span className="eyebrow-dot" /> صوت قريب منك</div>
            <h1>اكتشف صوت اليمن<br /><em>في مكان واحد.</em></h1>
            <p>استمع إلى محطاتك المفضلة، وتعرّف على أصوات جديدة من كل مدينة. بثّ مباشر، واضح، ويمشي مع يومك.</p>
            <div className="hero-actions">
              <a className="primary-button" href="#stations">استكشف المحطات <ArrowLeft size={17} /></a>
              <a className="quiet-button" href="#about"><Headphones size={17} /> كيف يعمل هدهد؟</a>
            </div>
            <div className="hero-note"><span className="live-pulse" /> بث مباشر من محطات موثوقة</div>
          </div>
          <div className="hero-art">
            <img className="hero-mascot" src="/assets/images/mascot/mascot_onboarding.webp" alt="" width={1200} height={1258} fetchPriority="high" aria-hidden="true" onError={event => { event.currentTarget.style.display = 'none'; }} />
            <a
              className="floating-chip chip-top chip-cta"
              href={GOOGLE_PLAY_URL}
              target="_blank"
              rel="noopener noreferrer"
              aria-label="تحميل تطبيق هدهد إف إم من متجر Google Play (يفتح في علامة تبويب جديدة)"
            >
              <GooglePlayIcon size={18} />
              <span className="chip-cta-labels">
                <small>متوفر على</small>
                <strong>Google Play</strong>
              </span>
            </a>
            <div className="floating-chip chip-bottom" aria-hidden="true"><Volume2 size={14} /> استمع براحتك</div>
          </div>
        </section>

        <section className="stats-strip" aria-label="إحصاءات المحطات">
          <StatItem value={loadState === 'ready' ? stations.length : '—'} label="محطة نشطة" icon={<Radio size={19} />} />
          <StatItem value={loadState === 'ready' ? cityOptions.length : '—'} label="منطقة تغطية" icon={<MapPin size={19} />} />
          <StatItem value={loadState === 'ready' ? liveCount : '—'} label="تبث الآن" icon={<Volume2 size={19} />} />
          <div className="stats-message"><Sparkles size={18} /><span>تجربة استماع عربية، مصممة لك</span></div>
        </section>

        <section className="content-section featured-section" id="featured">
          <SectionHeading eyebrow="اختيارات هدهد" title="محطات تستحق أن تسمعها" description="محطات مميزة اختارتها لك هدهد — ابدأ الاستماع بضغطة واحدة." />
          {loadState === 'loading' && <div className="featured-grid"><FeaturedSkeleton /><FeaturedSkeleton /><FeaturedSkeleton /></div>}
          {loadState === 'error' && <ErrorState message={loadError} onRetry={() => void loadStations()} />}
          {loadState === 'ready' && featuredStations.length === 0 && <EmptyState compact title="لا توجد محطات مميزة حالياً" description="ستظهر هنا المحطات التي يختارها فريق هدهد." />}
          {loadState === 'ready' && featuredStations.length > 0 && (
            <div className="featured-grid">
              {featuredStations.slice(0, 3).map((station, index) => (
                <FeaturedCard key={station.id} station={station} index={index} isPlaying={isPlaying && currentStationId === station.id} onPlay={() => void playStation(station)} />
              ))}
            </div>
          )}
        </section>

        {loadState === 'ready' && stations.length > 0 && recommendation && (
          <section className="recommendation-section" aria-labelledby="recommendation-title">
            <div className="recommendation-copy">
              <span className="recommendation-icon"><Sparkles size={21} /></span>
              <div><span className="section-eyebrow">{history.length ? 'استمعت إليها مؤخراً' : 'من محطات هدهد'}</span><h2 id="recommendation-title">تابع الاستماع إلى محطاتك</h2><p>{history.length > 0 ? 'عُد إلى آخر محطة متاحة استمعت إليها على هذا الجهاز.' : 'ابدأ بمحطة من الكتالوج. يُحفظ آخر استماع على هذا الجهاز فقط.'}</p></div>
            </div>
            <button className="recommendation-station" type="button" onClick={() => void playStation(recommendation)}>
              <StationArtwork station={recommendation} size="small" />
              <span><strong>{recommendation.name || 'محطة إذاعية'}</strong><small>{recommendation.cityNameAr || 'من محطات هدهد'}</small></span>
              <span className="round-play">{isPlaying && currentStationId === recommendation.id ? <Pause size={16} /> : <Play size={16} fill="currentColor" />}</span>
            </button>
          </section>
        )}

        {!detailId && <SponsoredPlacement />}
        <section className="content-section stations-section" id="stations">
          <div className="stations-heading"><SectionHeading eyebrow="الكتالوج الكامل" title="كل المحطات، أقرب إلى أذنك" description="ابحث باسم المحطة أو المدينة أو التردد، ثم اختر ما يناسب لحظتك." /><span className="count-badge">{loadState === 'ready' ? `${filteredStations.length} محطة` : '...'}</span></div>
          <div className="detail-actions" aria-label="مكتبتي"><button aria-pressed={library === 'all'} onClick={() => setLibrary('all')}>كل المحطات</button><button aria-pressed={library === 'favorites'} onClick={() => setLibrary('favorites')}>المفضلة على هذا المتصفح</button><button aria-pressed={library === 'recent'} onClick={() => setLibrary('recent')}>استمعت إليها مؤخراً</button><button onClick={clearHistory} disabled={!history.length}>مسح سجل الاستماع</button></div><p role="status">{storageMessage}</p>
          <div className="filters-bar">
            <label className="search-field"><Search size={19} /><input value={searchQuery} onChange={(event) => setSearchQuery(event.target.value)} placeholder="ابحث عن محطة، مدينة، أو تردد..." aria-label="البحث في المحطات" />{searchQuery && <button type="button" onClick={() => setSearchQuery('')} aria-label="مسح البحث"><X size={16} /></button>}</label>
            <button type="button" className={workingOnly ? 'city-filter active' : 'city-filter'} aria-pressed={workingOnly} aria-describedby={workingOnly ? 'working-streams-hint' : undefined} onClick={() => { setHealthNow(Date.now()); setWorkingOnly(value => !value); }}>البث السليم</button>
            <div className="city-filters" aria-label="تصفية حسب المنطقة">
              <a className={selectedCity === 'all' ? 'city-filter active' : 'city-filter'} href="?#stations" aria-current={selectedCity === 'all' ? 'page' : undefined}>كل المناطق</a>
              {cityOptions.map(([code, label]) => <a className={selectedCity === code ? 'city-filter active' : 'city-filter'} key={code} href={cityHref(code)} aria-current={selectedCity === code ? 'page' : undefined}>{label}</a>)}
            </div>
          </div>
          {workingOnly && <p id="working-streams-hint">حسب آخر فحص خلال 45 دقيقة؛ قد تختلف قابلية التشغيل على جهازك.</p>}
          {loadState === 'loading' && <div className="station-grid"><StationSkeleton /><StationSkeleton /><StationSkeleton /><StationSkeleton /></div>}
          {loadState === 'error' && <ErrorState message={loadError} onRetry={() => void loadStations()} />}
          {loadState === 'ready' && stations.length === 0 && <EmptyState title="لا توجد محطات نشطة حالياً" description="لم يتم العثور على محطات مفعّلة في الكتالوج. حاول مرة أخرى لاحقاً." />}
          {loadState === 'ready' && stations.length > 0 && filteredStations.length === 0 && (
            <EmptyState
              mascot={emptyLibrary === 'favorites' ? 'favorites' : emptyLibrary === 'recent' ? undefined : 'search'}
              title={workingOnly ? 'لا يوجد بث سليم حديث يطابق هذه الفلاتر' : emptyLibrary === 'favorites' ? 'لم تضف محطات إلى المفضلة بعد' : emptyLibrary === 'recent' ? 'لم تستمع إلى أي محطة بعد' : 'لم نعثر على محطة بهذا البحث'}
              description={workingOnly ? 'تبقى المحطات غير المفحوصة والأرشيف متاحة عند إيقاف الفلتر.' : emptyLibrary === 'favorites' ? 'اضغط على النجمة بجانب أي محطة لحفظها في المفضلة على هذا المتصفح.' : emptyLibrary === 'recent' ? 'ابدأ الاستماع إلى محطة لتظهر هنا على هذا المتصفح.' : 'جرّب اسماً آخر أو أزل فلتر المدينة للبحث في كل المحطات.'}
              actionLabel="إظهار كل المحطات"
              onAction={() => { setSearchQuery(''); setSelectedCity('all'); setLibrary('all'); setWorkingOnly(false); }}
            />
          )}
          {loadState === 'ready' && filteredStations.length > 0 && <div className="station-grid">{filteredStations.map((station) => <StationCard key={station.id} favorite={favorites.includes(station.id)} onFavorite={() => toggleFavorite(station.id)} station={station} isPlaying={isPlaying && currentStationId === station.id} onPlay={() => void playStation(station)} />)}</div>}
        </section>

        {accountOpened && <FeatureBoundary><Suspense fallback={<section className="content-section" id="account" role="status">جارٍ تحميل الحساب…</section>}><AccountPanel createRepository={createAccount} stations={stations} selectedStationId={detailStation?.id || null} /></Suspense></FeatureBoundary>}
        {!detailId && <AppCtaSection />}
        <section className="about-section" id="about">
          <div className="about-mark"><img src="/assets/images/branding/app_icon_1024.png" alt="" width={59} height={59} loading="lazy" /></div>
          <div><span className="section-eyebrow">هدهد إف إم</span><h2>صوت محلي، بتجربة أبسط.</h2><p>هدهد يجمع المحطات النشطة من الكتالوج الرسمي في مكان واحد. بيانات المحطات تُقرأ مباشرة من المصدر الرسمي للمنصة.</p></div>
          <a className="about-link" href="#top">العودة إلى الأعلى <ChevronLeft size={17} /></a>
        </section>
        </>}
        <footer className="site-footer content-section">
          <div className="footer-cta-card">
            <div className="footer-cta-copy">
              <span className="footer-badge"><Sparkles size={13} /> تطبيق هدهد إف إم الرسمي</span>
              <h3>استمع إلى راديو اليمن أينما كنت</h3>
              <p>تشغيل مستمر في الخلفية، إشعارات البرامج المباشرة، وسرعة فائقة على هاتفك الأندرويد.</p>
            </div>
            <GooglePlayButton variant="default" size="normal" />
          </div>
          <PlatformLinks />
          <div className="footer-bottom-bar">
            <div className="footer-copyright">
              <span>هدهد إف إم — المنصة الإذاعية اليمنية الموحدة</span>
            </div>
            <div className="footer-legal-links">
              <a href="https://hudhud-fm-admin-sanadev.web.app/privacy">سياسة الخصوصية</a>
              <a href="https://hudhud-fm-admin-sanadev.web.app/terms">الشروط</a>
              <a href="https://hudhud-fm-admin-sanadev.web.app/account-deletion">معلومات حذف الحساب</a>
              <a href={GOOGLE_PLAY_URL} target="_blank" rel="noopener noreferrer">Google Play</a>
            </div>
          </div>
        </footer>
      </main>

      {currentStation && <div className={playerError ? 'player-dock has-error' : 'player-dock'} role="status">
        <StationArtwork station={currentStation} size="tiny" />
        <div className="player-info"><strong>{currentStation.name || 'محطة إذاعية'}</strong><span>{playerError || (playback.status === 'connecting' ? 'جارٍ الاتصال بالبث…' : isPlaying ? `على الهواء الآن — ${currentStation.name?.trim() || 'محطة إذاعية'}` : 'البث متوقف مؤقتاً')}</span></div>
        {playerError && <span className="player-error"><CircleAlert size={15} /> {playerError}</span>}
        <button className="player-toggle" type="button" disabled={playback.status === 'connecting'} onClick={() => player.current?.select(currentStation)} aria-label={isPlaying ? 'إيقاف البث' : 'تشغيل البث'}>{isPlaying ? <Pause size={18} /> : <Play size={18} fill="currentColor" />}</button>
        <button className="player-close" type="button" onClick={stopPlayback} aria-label="إغلاق المشغل"><X size={17} /></button>
      </div>}
    </div>
  );
}

function StatItem({ value, label, icon }: { value: number | string; label: string; icon: React.ReactNode }) {
  return <div className="stat-item"><span className="stat-icon">{icon}</span><strong>{value}</strong><span>{label}</span></div>;
}

function SectionHeading({ eyebrow, title, description }: { eyebrow: string; title: string; description: string }) {
  return <div className="section-heading"><span className="section-eyebrow">{eyebrow}</span><h2>{title}</h2><p>{description}</p></div>;
}

function StationArtwork({ station, size = 'normal' }: { station: Station; size?: 'tiny' | 'small' | 'normal' }) {
  const [imageFailed, setImageFailed] = useState(false);
  const [placeholderFailed, setPlaceholderFailed] = useState(false);
  useEffect(() => {
    setImageFailed(false);
    setPlaceholderFailed(false);
  }, [station.logoUrl]);
  const validLogo = isHttpUrl(station.logoUrl);
  return <div className={`station-art ${size} palette-${station.id.charCodeAt(0) % 5}`}>
    {validLogo && !imageFailed ? (
      <img
        src={station.logoUrl}
        alt={`شعار ${station.name || 'المحطة'}`}
        onLoad={() => setImageFailed(false)}
        onError={() => setImageFailed(true)}
      />
    ) : !placeholderFailed ? (
      <img
        src="/images/station_placeholder.webp"
        alt={`شعار ${station.name || 'المحطة'}`}
        className="placeholder-mascot"
        onError={() => setPlaceholderFailed(true)}
      />
    ) : (
      <span aria-label={`حرف ${station.name || 'المحطة'}`}>{initials(station.name || 'هدهد')}</span>
    )}
  </div>;
}

function FeaturedCard({ station, index, isPlaying, onPlay }: { station: Station; index: number; isPlaying: boolean; onPlay: () => void }) {
  const healthState = resolveStreamHealthState(station);
  const isStopped = healthState === 'temporarilyStopped';
  const noSource = healthState === 'noOnlineSource';
  return <article className={`featured-card featured-${index}`}><div className="featured-top"><span className="featured-label"><Star size={13} fill="currentColor" /> مميز</span><span className={`live-label ${isStopped || noSource ? 'stopped' : ''}`}>{healthState === 'available' && <i />}{streamHealthLabels[healthState]}</span></div><StationArtwork station={station} size="normal" /><div className="featured-details"><h3><a href={stationHref(station.id)}>{station.name || 'محطة إذاعية'}</a></h3><span>{station.cityNameAr || 'من محطات هدهد'}{station.frequency ? ` · ${station.frequency}` : ''}</span><p>{station.tagline || station.description || 'استمع إلى هذه المحطة من هدهد إف إم.'}</p></div><button className="card-play" type="button" disabled={noSource} onClick={onPlay} aria-label={`${isPlaying ? 'إيقاف' : 'تشغيل'} ${station.name || 'المحطة'}`}>{isPlaying ? <Pause size={17} /> : <Play size={17} fill="currentColor" />}</button></article>;
}

function StationCard({ station, isPlaying, onPlay, favorite, onFavorite }: { station: Station; isPlaying: boolean; onPlay: () => void; favorite: boolean; onFavorite(): void }) {
  const healthState = resolveStreamHealthState(station);
  const isStopped = healthState === 'temporarilyStopped';
  const noSource = healthState === 'noOnlineSource';
  return <article className="station-card"><div className="station-card-visual"><StationArtwork station={station} size="normal" /><span className={isStopped || noSource ? 'card-status stopped' : healthState === 'available' ? 'card-status live' : 'card-status'}>{healthState === 'available' && <i />}{streamHealthLabels[healthState]}</span><button className="card-play" type="button" disabled={noSource} onClick={onPlay} aria-label={`${isPlaying ? 'إيقاف' : 'تشغيل'} ${station.name || 'المحطة'}`}>{isPlaying ? <Pause size={17} /> : <Play size={17} fill="currentColor" />}</button></div><div className="station-card-content"><div><h3><a href={stationHref(station.id)}>{station.name || 'محطة إذاعية'}</a></h3>{station.nameEn && <span className="name-en">{station.nameEn}</span>}</div><span className="city-name"><MapPin size={14} /> {station.cityNameAr || 'غير محدد'}{station.frequency ? ` · ${station.frequency}` : ''}</span><p>{station.tagline || station.description || 'استمع إلى صوت هذه المحطة عبر هدهد إف إم.'}</p><div className="card-footer"><span>{station.isVerified ? 'موثقة من هدهد' : 'من كتالوج هدهد'}</span><button aria-pressed={favorite} onClick={onFavorite} aria-label={`${favorite ? 'إزالة من المفضلة' : 'أضف إلى المفضلة'} ${station.name}`}>{favorite ? '★' : '☆'}</button><a href={stationHref(station.id)}>التفاصيل</a></div></div></article>;
}

function EmptyState({ title, description, compact = false, mascot, actionLabel, onAction }: { title: string; description: string; compact?: boolean; mascot?: 'search' | 'favorites'; actionLabel?: string; onAction?: () => void }) {
  return <div className={compact ? 'state-panel compact' : 'state-panel'}>{mascot ? <img className="state-mascot" src={`/assets/images/mascot/mascot_empty_${mascot}.webp`} alt="" width={160} height={160} loading="lazy" onError={event => { event.currentTarget.style.display = 'none'; }} /> : <span className="state-icon"><Radio size={22} /></span>}<h3>{title}</h3><p>{description}</p>{actionLabel && onAction && <button className="text-button" type="button" onClick={onAction}>{actionLabel} <ArrowLeft size={15} /></button>}</div>;
}

function ErrorState({ message, onRetry }: { message: string; onRetry: () => void }) {
  return <div className="state-panel error-panel"><img className="state-mascot" src="/assets/images/mascot/mascot_offline.webp" alt="" width={160} height={160} loading="lazy" onError={event => { event.currentTarget.style.display = 'none'; }} /><h3>تعذر تحميل المحطات</h3><p>{message}</p><button className="retry-button" type="button" onClick={onRetry}><RefreshCw size={16} /> إعادة المحاولة</button></div>;
}

function FeaturedSkeleton() {
  return <div className="featured-card skeleton-card"><span /><span /><div /><div /><div /></div>;
}

function StationSkeleton() {
  return <div className="station-card skeleton-station"><div /><section><span /><span /><span /><span /></section></div>;
}
