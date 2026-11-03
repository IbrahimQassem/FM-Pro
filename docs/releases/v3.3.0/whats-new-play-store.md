# Google Play Release Notes (Since v3.0.5 Build 35 -> v3.3.0 Build 38)

## 1. Google Play Console Snippets (Ready to copy & paste)

### Arabic (`ar`)
```text
ما الجديد في الإصدار 3.3.0:
• توفير استهلاك الإنترنت: إيقاف تدفق البث المباشر فوراً عند الإيقاف المؤقت لمنع استهلاك البيانات في الخلفية.
• ميزة حفظ الحلقات تلقائياً في الذاكرة المؤقتة لتقليل استهلاك النت عند إعادة الاستماع.
• إضافة خيار "توفير البيانات" في إعدادات الحساب.
• تحسين سرعة تحميل الصور وتقليل حجم استهلاكها للذاكرة والإنترنت.
• روابط وتواصل رسمي مباشر مع الإذاعات عبر وسائل التواصل والواتساب.
• تحسينات شاملة في الأداء واستقرار البث ودعم أحدث إصدارات أندرويد (SDK 36).
```

### English (`en-US`)
```text
What's new in version 3.3.0:
• Data Conservation: Live radio stops streaming instantly when paused to prevent background data drain.
• On-demand episode caching to save bandwidth on repeated playback and seeking.
• New "Data Saver" toggle in Account Settings.
• Optimized image loading with reduced network and memory footprint.
• Direct social connectivity and official station contact channels.
• Performance improvements, enhanced playback stability, and full Android 16 (SDK 36) compatibility.
```

---

## 2. Detailed Release Changelog (v3.0.5 -> v3.3.0)

### Arabic (العربية - تفصيلي)

#### هدهد FM — الإصدار 3.3.0 (Build 38)
تحديث شامل يركز على ترشيد استهلاك بيانات الهاتف، وتحسين استقرار وسرعة البث، وتطوير تجربة الاستماع وإدارة المحتوى الإذاعي منذ إصدار 3.0.5:

1. **ترشيد استهلاك الإنترنت وبيانات الهاتف (Network & Data Conservation):**
   - **إيقاف البث الفوري بدون تسريب (Zero-Leak Pause):** عند إيقاف البث المباشر مؤقتاً، يقوم التطبيق بقطع الاتصال بالخادم نهائياً وفورياً، مما يمنع استهلاك باقة الإنترنت في الخلفية، مع الحفاظ الكامل على حالة المشغل وشريط التحكم المصغر لإعادة الاتصال بلحظة البث المباشر عند الاستئناف.
   - **تخزين مؤقت للحلقات والبودكاست (Episode Caching):** حفظ المقاطع والحلقات المسجلة محلياً أثناء الاستماع، لمنع إعادة تحميل نفس البيانات عند التقديم/الترجيع أو تكرار الاستماع.
   - **تقييد أحجام الصور المنقولة:** فرض أبعاد وحدود قصوى لضغط وتخزين الصور مؤقتاً لجميع بطاقات الإذاعات، والبنرات الإعلانية، وشاشات البرامج والصور الرمزية.
   - **وضع توفير البيانات (Data Saver Mode):** خيار جديد مخصص في شاشة الحساب يتيح للمستخدمين التحكم بخصائص توفير الاستهلاك.

2. **التواصل الاجتماعي والربط المباشر مع المحطات (منذ v3.1.0):**
   - إضافة أزرار تفاعلية في شاشة تفاصيل الإذاعة لفتح منصات التواصل الرسمية (فيسبوك، واتساب، يوتيوب، تويتر/X، إنستغرام، والموقع الإلكتروني).
   - توثيق تفاصيل الاستوديوهات والموجات الأرضية (FM) وترددات البث وبيانات RDS.

3. **أتمتة إدارة البرامج والحلقات ومزامنة RSS (منذ v3.2.0):**
   - تحسين مزامنة خلاصات البرامج الصوتية (RSS Feeds) ومعالجة الروابط وحفظ الحلقات الجديدة ذرياً.
   - تحسين دقة جدول البرامج "يُبث الآن" وسلاسة الانتقال بين الحلقات.

4. **لوحة الإدارة الموسعة (Web Admin):**
   - دعم البحث المباشر عن المستخدمين بالبريد الإلكتروني وتعيين صلاحيات المسؤولين المميزين (Super Admins).
   - تصدير تقارير الإذاعات والمحتوى بصيغة Excel (44 عموداً باللغة العربية).

5. **المطابقة والأمان:**
   - التوافق التام مع متطلبات متجر Google Play بدعم Android 16 (API Level 36).
   - حل نهائي لأي تعارض في استعلامات الحزم (Queries) وضمان التثبيت الموثوق لجميع أجهزة أندرويد.

---

### English (Detailed)

#### HudHud FM — Version 3.3.0 (Build 38)
A comprehensive milestone release focused on mobile data conservation, playback reliability, rich station connectivity, and full compatibility with Google Play standards since v3.0.5:

1. **Network & Mobile Data Conservation:**
   - **Zero-Leak Live Radio Pause:** Pausing live radio immediately severs the underlying streaming socket at the native engine level (`_player.stop()`), eliminating background data drain. Full UI state and miniplayer controls are preserved, reconnecting to the live edge seamlessly on resume.
   - **On-Demand Episode Caching:** Program episodes and recorded podcasts utilize local disk caching (`LockCachingAudioSource`), preventing duplicate data downloads when seeking or replaying audio.
   - **Bounded Remote Image Asset Loading:** Enforced memory and disk bounds on all cached network images (station cards, banners, miniplayer, now-playing sheet, programs, and avatars), drastically reducing network payload and device RAM overhead.
   - **Data Saver Mode:** Added a dedicated user toggle in Account Settings with full Arabic and English support.

2. **Station Social Connectivity & Verification (since v3.1.0):**
   - Direct interactive action chips for official station social links (Facebook, WhatsApp, YouTube, X/Twitter, Instagram, and web portals).
   - Rich internal broadcast metadata capturing FM frequencies, studio locations, transmission power, and RDS identifiers.

3. **Content Lifecycle & Podcast Ingestion (since v3.2.0):**
   - High-reliability RSS podcast ingestion with atomic episode counts and auto-retry error handling.
   - Enhanced dynamic "Now Playing" schedule resolution and seamless episode navigation.

4. **Web Admin Enhancements:**
   - Direct email search for user management and Super Admin privilege assignment.
   - Comprehensive 44-column RTL Excel workbook export for administrative audits.

5. **Compliance & Performance:**
   - Strict compliance with Google Play requirements targeting Android 16 (Target SDK 36).
   - Fully compliant Android 11+ `<queries>` manifest intents, ensuring zero installation errors across all device manufacturers.
