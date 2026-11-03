# Short Lock-Screen Notification — v3.3.0

```yaml
notification:
  title: "هدهد FM صار أخف وأوفر ⚡"
  body: "وفر رصيدك واستمع بدون انقطاع مع الإصدار 3.3.0 الجديد!"
```

## Arabic Notification Copy
* **العنوان**: هدهد FM صار أخف وأوفر ⚡
* **المحتوى**: وفر رصيدك واستمع بدون انقطاع مع الإصدار 3.3.0 الجديد!

## English Notification Copy
* **Title**: HudHud FM: Lighter & Smarter ⚡
* **Body**: Save mobile data and stream smoothly with update v3.3.0!

---

## JSON Payload
```json
{
  "message": {
    "topic": "all_users",
    "notification": {
      "title": "هدهد FM صار أخف وأوفر ⚡",
      "body": "وفر رصيدك واستمع بدون انقطاع مع الإصدار 3.3.0 الجديد!"
    },
    "data": {
      "click_action": "FLUTTER_NOTIFICATION_CLICK",
      "target_type": "home",
      "version": "3.3.0"
    }
  }
}
```
