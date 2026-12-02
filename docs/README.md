# HudHud FM documentation map

هذا الفهرس يحدد سلطة التوثيق لتطبيق Flutter المستقل. لا تنسخ القرارات بين
الملفات؛ اربط بالعقد المالك للقرار.

## العقود الملزمة

- [المعمارية وإدارة الحالة](contracts/architecture-contract.md)
- [Firebase والبيانات](contracts/firebase-data-contract.md)
- [الأمان والخصوصية](contracts/security-privacy-contract.md)
- [المنتج وUX وإمكانية الوصول](contracts/product-ux-contract.md)
- [التشغيل الصوتي](contracts/playback-contract.md)
- [ترشيد استهلاك البيانات وحركة الشبكة](contracts/network-data-conservation-contract.md)
- [الحملات والشراكات الإعلانية](contracts/advertising-contract.md)
- [البرامج والحلقات والجدول](contracts/station-content-contract.md)
- [الحسابات والتعليقات والإشعارات](contracts/account-comments-notifications-contract.md)
- [الجودة والإصدار](contracts/quality-release-contract.md)
- [جاهزية الإطلاق والإنتاج](contracts/release-readiness-contract.md)
- [آلية النشر للإنتاج](contracts/deployment-mechanism-contract.md)
- [هوية الماركة وشخصية الماسكوت](contracts/mascot-brand-identity-contract.md)
- [أتمتة المحتوى ودورة الحياة](contracts/content-automation-contract.md)

## التشغيل

- [صور نماذج الإدارة](operations/admin-images.md): رفع ملف أو لصق رابط، ضغط
  محدود الحجم، صلاحيات خادمية واحتفاظ آمن للصور القابلة لإعادة الاستخدام.

- [مراجعة كتالوج الجغرافيا](operations/location-catalog-owner-review.md):
  مقارنة معرّفات المواقع الحالية ومقترح التصنيف الذي يحتاج اعتماد المالك.

- [ترحيل النطاق العربي](operations/regional-location-migration.md): تصنيف مستقل،
  معاينة ونسخة احتياطية، تحديث ذري للمحطات والمرجع واستعادة مشروطة.

- [تعبئة هويات المحتوى القديم](operations/content-identity-backfill.md): معاينة
  محددة النطاق، مفاتيح create-only، إثبات اكتمال واستئناف واستعادة خاصة بالمحاولة.

- [تنظيف المواقع واستعادتها بأمان](operations/location-cleanup.md): معاينة جافة،
  تقرير مراجعة ونسخة احتياطية قبل الحذف، واستئناف واستعادة محدودان.

- [تحسين نتائج Codex وGemini](operations/ai-performance.md): سياق موجّه، حفظ
  تسليم المهام، تعلّم موثّق، ومقارنة جودة النتائج قبل توسيع اعتماد ECC.

- [تجربة ECC المحدودة](operations/ecc-pilot.md): مهارة مراجعة محلية، مصدر مثبت،
  وإعادة إنتاج خلل PL-03 على المحاكي دون تغيير سلوك التطبيق.

- [قالب لقطات App Store وGoogle Play](../store-listing-generator/store-screenshots/README.md):
  ستة تصاميم عربية/إنجليزية بالمظهرين وعلى منصتي Apple/Android، بمعاينة محلية
  وتصدير 48 لقطة و8 لوحات عرض.

- [إعداد Gemini CLI لكل المشروع](operations/gemini-workspace-setup.md): إعادة استخدام
  Skills والعقود المشتركة، مع إعدادات Gemini وMCP وHooks والإضافة المحلية.

- [إعداد Codex لكل المشروع](operations/codex-workspace-setup.md): Skills وPlugins
  وMCP وقواعد المكونات وHooks، مع خطوات التفعيل والتحقق وحدود الصلاحيات.

- [تسليم مرشح الإصدار](release/release-candidate-handoff.md): إعداد الحزم والنشر
  المتوافق وقائمة الأدلة الخارجية المتبقية قبل الاعتماد.

- [مراجعة خطة جاهزية المتاجر — 2026-09-06](release/store-release-readiness-review-2026-09-06.md):
  نتائج فحص الكود والاختبارات، موانع الإصدار وخطة إغلاقها؛ ليست اعتمادًا للنشر.
- `README.md`: إعداد المطور والأوامر المختصرة.
- [دليل تشغيل إشراف UGC](operations/ugc-moderation-runbook.md): المهل، القرارات،
  التصعيد والمراجعة الدورية.
- [إعداد توثيق البريد ومزودي الدخول](operations/auth-provider-setup.md): Secret
  Manager وإعداد Google وFacebook وApple لكل منصة.
- [أدلة Google Play لـUGC والحذف](release/google-play-ugc-evidence.md): ترتيب
  النشر ومصفوفة اللقطات والتحقق.
- [جاهزية المصادقة في Development](release/auth-readiness-development.md): نتيجة
  تدقيق AUTH-01..05 والفجوات الخارجية المتبقية دون أسرار.
- `AGENTS.md`: حدود العمل، قراءة العقود، توزيع الأدوار والتحقق.
- `.agents/roles/`: مسؤوليات التسليم وحدود كل دور.

## مراجع التخطيط

- [ورقة قبول الأجهزة لنوفمبر2026](release/november-2026-device-acceptance.md):
  سياق القياس ومصفوفة الصوت والإشعارات دون افتراض نجاح جلسة جهاز حقيقي.

- [تدقيق اكتمال نوفمبر2026](release/november-2026-completion-audit.md):
  مطابقة شروط كل بطاقة بالأدلة والفجوات التي ما زالت مفتوحة.

- [حزمة القبول المحلي لنوفمبر2026](release/november-2026-local-acceptance.md):
  أدلة الاختبارات والحزم وبصماتها وحدود قبول الأجهزة والجغرافيا.

- [مراجعة تطوير 17–24 أكتوبر 2026](roadmap/development-review-2026-10-24.md):
  مراجعة التغييرات المدمجة والفجوات المتبقية وأدلة التحقق وحدودها.
- [خارطة طريق نوفمبر 2026](roadmap/november-2026-roadmap.md): إصلاحات الموثوقية
  والبيانات، اكتشاف البث السليم، وتحسين مشغل الحلقات وفق السعة وبوابات القبول.
- [سجل تنفيذ نوفمبر 2026](roadmap/november-2026-execution.md): حالة البطاقات،
  أدلة الاختبارات، القرارات والخطوة التالية.

- [المراجعة الشاملة للمنصة — 2026-09-27](roadmap/platform-review-2026-09-27.md):
  مطابقة الخطط القديمة بالمصدر، 39 تدفقًا، 24 بند دين/فجوة، ونتائج التحقق الحالية.
- [خطة تطوير المنصة الموحدة](roadmap/platform-development-plan.md):
  17 بطاقة مرتبة بالاعتماديات والملاك ومعايير القبول، ومقترحات المميزات المستقبلية.

- [تحليل الراديو وقرار منظومة الحملات — 2026-09-20](decisions/0005-radio-reliability-and-direct-advertising.md):
  الأدلة، حدود التشخيص، العقود والمراحل التجارية والتقنية.

- [قرار حسابات واكتشاف الموقع العام](decisions/0004-public-web-accounts-and-discovery.md):
  التصفح العام، الحسابات الاختيارية، الروابط وتنبيهات المتصفح.

- [خطة تطوير الموقع العام](roadmap/public-web-development-plan.md):
  موثوقية الاستماع، قابلية الاستخدام، الاكتشاف والتكامل الاختياري للحسابات.
- [تسليم تطوير الموقع العام](roadmap/public-web-development-handoff.md):
  التغييرات والاختبارات والأدلة المحلية وما تبقى.

- [قرار متابعة المحطات وإشعارات الحلقات](decisions/0003-station-subscriptions-and-alerts.md):
  رحلة المتابعة، تسجيل الأجهزة، الإرسال الموجّه وحدود التطوير.

- [مراجعة وخطة تطوير تطبيق Flutter](roadmap/flutter-app-development-plan.md):
  مراجعة الكود، أولويات الإصلاح وتحسين الشاشات وشرائح التطوير؛ إصدار التطبيق خارج النطاق.
- [تسليم تطوير المتابعة والإشعارات](roadmap/flutter-subscriptions-handoff.md):
  الملفات والتحقق وحدود التشغيل المحلي.
- [تسليم استكمال تطوير Flutter](roadmap/flutter-continuation-handoff.md):
  إصلاحات التوقيت والواجهات، اختبارات الرحلات، القياسات وحدود التحقق المحلي.
- [تدقيق قبول تطوير Flutter](roadmap/flutter-app-acceptance-audit.md):
  متطلبات الإنجاز والأدلة والحالات المتبقية لكل شريحة.
- [خطة خفض استهلاك البيانات في تطبيق Flutter](roadmap/mobile-data-consumption-plan.md):
  نطاق الشريحة، القيود، أدلة التكرار، والقياس والبوابات المتبقية.

- [خطة إعادة تصميم لوحة الإدارة](roadmap/admin-web-redesign-plan.md): تغطية شاشات
  التطبيق، فجوات التحكم، UI/UX والثيم، شرائح التنفيذ ومعايير التحقق للوحة `web_admin`.

- [قرار حدود بيئة الإصدار والحساب](decisions/0002-store-release-boundaries.md):
  هوية Auth المشتركة، حذف الجذرين، التحقق الموثوق ونطاق صور الحساب والمشاركة.
- [خطة تنفيذ الإصدار وتوزيع الوكلاء](release/store-release-execution-plan.md):
  مهام إغلاق موانع المتاجر، الأدوار والاعتماديات وملكية الملفات وسجل أدلة الإنجاز.
- [قرار توثيق البريد برمز رقمي](decisions/0001-email-verification-code.md): اختيار
  الرمز وضوابط الأمان والاحتفاظ والرجوع.
- [خارطة طريق مقترحات التطوير](roadmap/development-proposals.md):
  امتثال UGC وتوثيق الحساب والدخول الاجتماعي، ثم ترتيب شرائح المفضلة
  والاشتراكات والمزايا الناتجة وجاهزية الإصدار.
- [حصر قدرات التطبيق القديم](reference/legacy-app-capability-inventory.md):
  لقطة غير ملزمة للعمليات والخدمات والمميزات وحالتها وقرار ترحيلها المقترح.

## قواعد الصيانة

1. العقد يصف ما يجب أن يبقى صحيحًا، والكود والاختبارات يثبتان السلوك الحالي.
2. أي تغيير state management أو routing أو schema أو بيئة Firebase أو تقنية
   playback ملزمة يحتاج قرارًا موثقًا قبل إنشاء مسارين متنافسين.
3. ملفات Firebase المحلية والأدلة المؤقتة ونتائج build ليست مصادر حقيقة.
4. لا يحمل هذا المشروع حالة أو عقود تطبيق `FM-Pro`؛ الجرد التاريخي مرجع
   للتخطيط فقط ولا يتقدم على عقود Flutter.
