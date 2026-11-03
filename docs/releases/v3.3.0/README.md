# HudHud FM v3.3.0 — Major Production Release & Data Conservation

<div align="center">

![HudHud FM Official Badge](media/app_logo_circle.png)

### «استمع بلا توقف.. وبأقل استهلاك | هدهد إف إم 3.3»
**Data Conservation, Smart Episode Caching, and Google Play Production Release**

[![Release Version](https://img.shields.io/badge/version-3.3.0%2B38-8E3E63.svg)](release-notes.md)
[![Status](https://img.shields.io/badge/status-PRODUCTION%20READY-1A8F5A.svg)](release-validation.md)
[![Tests](https://img.shields.io/badge/tests-400%20PASSED-success.svg)](release-validation.md)
[![Target](https://img.shields.io/badge/Google%20Play-SDK%2036%20Compliant-D4AF37.svg)](whats-new-play-store.md)

[📱 **حزمة التواصل الاجتماعي التفاعلية (Social Kit)**](social-kit.html) • [📄 **عقد ترشيد البيانات (Contract)**](../../contracts/network-data-conservation-contract.md) • [🎨 **حزمة الوسائط (Media Kit)**](media/README.md) • [🛒 **نصوص Google Play**](whats-new-play-store.md)

</div>

---

## 1. نظرة عامة على الإصدار (Executive Overview)

يُمثّل الإصدار **v3.3.0 (Build 38)** نقلة نوعية في تجربة استماع إذاعات اليمن، حيث استجاب الفريق الهندسي لملاحظات المستمعين حول استهلاك باقة الإنترنت عبر تدشين **منظومة ترشيد استهلاك البيانات المتكاملة (Network & Data Conservation Architecture)**.

يعالج هذا الإصدار بشكل جذري استهلاك البيانات في الخلفية، ويضيف ميزة الكاش الذكي للحلقات الصوتية والبودكاست، ويقيد استهلاك الصور والأصول الرسومية، مع الامتثال الصارم لأحدث متطلبات Google Play عبر استهداف Android 16 (API Level 36) وتوقيع الحزمة الرسمية بشهادة الإنتاج المعتمدة.

---

## 2. حزمة الوسائط والحملة الرقمية (Visual Media Kit)

تم تصميم وإنتاج حزمة وسائط ثلاثية الأبعاد متكاملة تراعي الهوية اللونية الملكية العنابية (`#8E3E63` / `#8B2648`) وتعتمد **الماسكوت الأصلي المعتمد لتطبيق هدهد إف إم**:

### 📱 الملصقات الترويجية المعتمدة (Posters)

| الملصق الترويجي | المفهوم الفني والرسالة | الأصول وروابط التحميل |
| :--- | :--- | :--- |
| **Poster 01: Zero-Leak & Data Saver**<br>![Poster 01](media/poster_01_data_saver_square.jpg) | **«استمع بلا توقف.. وبأقل استهلاك»**<br>إبراز ميزة إيقاف التدفق الفوري في الخلفية، ودرع توفير البيانات مع الهدهد الأصلي بشاشات المشغل الحي. | • [Master PNG (896×1200)](media/poster_01_data_saver.png)<br>• [Optimized JPG (3:4)](media/poster_01_data_saver.jpg)<br>• [مربع 1:1](media/poster_01_data_saver_square.jpg)<br>• [المواصفة الفنية](POSTERS/POSTER_01_DATA_SAVER.md) |
| **Poster 02: Smart Episode Caching**<br>![Poster 02](media/poster_02_episode_caching_square.jpg) | **«برامجك وبودكاستك.. في جيبك دائماً»**<br>حفظ الحلقات المسجلة تلقائياً للاستماع المتكرر والتقديم والترجيع بدون استهلاك نت إضافي. | • [Master PNG (896×1200)](media/poster_02_episode_caching.png)<br>• [Optimized JPG (3:4)](media/poster_02_episode_caching.jpg)<br>• [مربع 1:1](media/poster_02_episode_caching_square.jpg)<br>• [المواصفة الفنية](POSTERS/POSTER_02_EPISODE_CACHING.md) |
| **Poster 03: Speed & Android 16**<br>![Poster 03](media/poster_03_performance_sdk36_square.jpg) | **«أداء فائق واستقرار استثنائي»**<br>استقرار فائق ومطابقة كاملة لمتطلبات Google Play بنظام أندرويد 16 (SDK 36) وسرعة استجابة فورية. | • [Master PNG (896×1200)](media/poster_03_performance_sdk36.png)<br>• [Optimized JPG (3:4)](media/poster_03_performance_sdk36.jpg)<br>• [مربع 1:1](media/poster_03_performance_sdk36_square.jpg)<br>• [المواصفة الفنية](POSTERS/POSTER_03_PERFORMANCE_SDK36.md) |

### 🖼️ البانرات الترويجية وغرافيك المتجر (Landscape Banners & Feature Graphics)

| البانر الترويجي | الرسالة والمفهوم | الأبعاد والروابط |
| :--- | :--- | :--- |
| **Banner 01: Live Studio & Data Saver**<br>![Banner 01](media/banner_01_feature_graphic_1024x500.jpg) | **«إذاعات اليمن كلها .. في مكان واحد»**<br>بانر عريض لاستوديو البث الحي مع شعار هدهد والماسكوت وواجهة توفير البيانات. | • [Google Play Feature Graphic PNG (1024×500)](media/banner_01_feature_graphic_1024x500.png)<br>• [Optimized Feature Graphic JPG](media/banner_01_feature_graphic_1024x500.jpg)<br>• [Widescreen 16:9 Master (1920×1080)](media/banner_01_live_studio.jpg) |
| **Banner 02: Multi-Device Ecosystem**<br>![Banner 02](media/banner_02_feature_graphic_1024x500.jpg) | **«أثير اليمن على كل شاشاتك — التطبيق ومشغل الويب»**<br>استعراض تكامل الويب `hudhudfm.com` وتطبيق الهاتف مع خريطة البث. | • [Google Play Feature Graphic PNG (1024×500)](media/banner_02_feature_graphic_1024x500.png)<br>• [Optimized Feature Graphic JPG](media/banner_02_feature_graphic_1024x500.jpg)<br>• [Widescreen 16:9 Master (1920×1080)](media/banner_02_ecosystem.jpg) |

---

## 3. أبرز الركائز الفنية في الإصدار (Key Technical Highlights)

1. **انقطاع فوري للبث بدون تسريب (Zero-Leak Pause):**  
   إغلاق مقبس الاتصال الأصلي (`_player.stop()`) فور الضغط على زر الإيقاف المؤقت، مما يوفر عشرات الميغابايتات في الخلفية مع الحفاظ على حالة المشغل المصغر.
2. **الكاش الذكي للحلقات (Episode Disk Caching):**  
   اعتماد `LockCachingAudioSource` لحلقات البودكاست والبرامج المسجلة لتقليل سحب البيانات عند التقديم أو إعادة الاستماع.
3. **تقييد أبعاد الصور والذاكرة (Bounded Image Cache):**  
   وضع حدود صارمة للذاكرة والتخزين على جميع صور المحطات والبنرات والبرامج في `CachedNetworkImage`.
4. **خيار «توفير البيانات» في الإعدادات:**  
   مفتاح تحكم مخصص في شاشة الحساب مع توطين كامل بالعربية والإنجليزية.
5. **مطابقة معايير Google Play 2026:**  
   استهداف `targetSdkVersion 36` وتأكيد سلامة استعلامات الحزم الفردية لمنع الخطأ 6003.

---

## 4. الفحص والاعتماد (Verification & Quality Gate)

* **التحليل البرمجي (`flutter analyze`):** اجتياز كامل بنتيجة 0 أخطاء و 0 تحذيرات.
* **اختبارات Flutter الآلية:** 400 اختبار ناجح (0 إخفاق).
* **اختبارات لوحة الإدارة (Web Admin):** 116 اختبار ناجح (0 إخفاق).
* **توقيع الإنتاج الرسمي:** حزمة App Bundle معتمدة وموقعة (`hudhud-fm-v3.3.0-b38-release.aab`).
