# Rich Feature Push Notification — v3.3.0

```yaml
notification:
  title: "📻 باقتك في أمان مع هدهد إف إم!"
  body: "وفر حتى 70% من استهلاك البيانات مع ميزة التوقف الفوري للبث وحفظ الحلقات تلقائياً. فعّل وضع توفير البيانات الآن."
  image_url: "https://sanadev-fm.web.app/assets/branding/poster_01_data_saver.jpg"
  target_type: "account_settings"
```

## Arabic Notification Copy (النص العربي)
* **العنوان**: 📻 باقتك في أمان مع هدهد إف إم!
* **المحتوى**: وفر حتى 70% من استهلاك البيانات مع ميزة التوقف الفوري للبث وحفظ الحلقات تلقائياً. افتح الإعدادات وفعّل وضع توفير البيانات الآن!

## English Notification Copy (النص الإنجليزي)
* **Title**: 📻 Save Your Mobile Data with HudHud FM!
* **Body**: Cut data usage by up to 70% with zero-leak live pausing and smart episode caching. Enable Data Saver mode now!

---

## JSON Payload for Web Admin & Firebase Console
```json
{
  "message": {
    "topic": "all_users",
    "notification": {
      "title": "📻 باقتك في أمان مع هدهد إف إم!",
      "body": "وفر حتى 70% من استهلاك البيانات مع ميزة التوقف الفوري للبث وحفظ الحلقات تلقائياً. فعّل وضع توفير البيانات الآن.",
      "image": "https://sanadev-fm.web.app/assets/branding/poster_01_data_saver.jpg"
    },
    "android": {
      "notification": {
        "image": "https://sanadev-fm.web.app/assets/branding/poster_01_data_saver.jpg",
        "icon": "ic_notification",
        "color": "#8E3E63"
      }
    },
    "apns": {
      "fcm_options": {
        "image": "https://sanadev-fm.web.app/assets/branding/poster_01_data_saver.jpg"
      }
    },
    "data": {
      "click_action": "FLUTTER_NOTIFICATION_CLICK",
      "target_type": "settings",
      "target_id": "data_saver",
      "version": "3.3.0"
    }
  }
}
```
