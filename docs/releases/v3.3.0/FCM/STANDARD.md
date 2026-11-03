# Standard Push Notification — v3.3.0

```yaml
notification:
  title: "جديد هدهد FM: ميزة توفير باقة الإنترنت ⚡"
  body: "استمع لإذاعاتك المفضلة الآن باستهلاك أقل لبيانات الهاتف وتحميل أسرع مع التحديث الجديد v3.3.0."
  target_type: "home"
```

## Arabic Notification Copy (النص العربي)
* **العنوان**: جديد هدهد FM: ميزة توفير باقة الإنترنت ⚡
* **المحتوى**: استمع لإذاعاتك المفضلة الآن باستهلاك أقل لبيانات الهاتف وتحميل أسرع مع التحديث الجديد v3.3.0. افتح التطبيق واستمتع بالتجربة!

## English Notification Copy (النص الإنجليزي)
* **Title**: New on HudHud FM: Smart Data Saver ⚡
* **Body**: Stream your favorite radio stations with significantly lower data usage and faster loading in v3.3.0!

---

## JSON Payload for Web Admin & Firebase Console
```json
{
  "message": {
    "topic": "all_users",
    "notification": {
      "title": "جديد هدهد FM: ميزة توفير باقة الإنترنت ⚡",
      "body": "استمع لإذاعاتك المفضلة الآن باستهلاك أقل لبيانات الهاتف وتحميل أسرع مع التحديث الجديد v3.3.0."
    },
    "data": {
      "click_action": "FLUTTER_NOTIFICATION_CLICK",
      "target_type": "home",
      "version": "3.3.0"
    }
  }
}
```
