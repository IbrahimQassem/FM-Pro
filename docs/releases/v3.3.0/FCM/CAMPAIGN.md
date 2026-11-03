# Push Notification Campaign Schedule — v3.3.0

* **Campaign**: Data Conservation & Performance Release (v3.3.0)
* **Audience Segments**: All subscribers (`all_users`), Engaged Listeners, Re-engagement.

---

## Campaign Calendar

### Trigger 1: Global Launch Announcement (Day 0)
* **Goal**: Inform existing users that the update is live with direct data-saving benefits.
* **Format**: Standard notification ([`STANDARD.md`](file:///Users/iq/AndroidStudioProjects/acceleration/hudhud_fm/docs/releases/v3.3.0/FCM/STANDARD.md)).
* **Timing**: Evening peak commuting/listening window (19:30 Sana'a time / UTC+3).
* **Target Topic**: `all_users`

### Trigger 2: Rich Feature Spotlight (Day 2)
* **Goal**: Highlight the Data Saver toggle with rich visual preview to drive feature adoption.
* **Format**: Rich Feature with poster image ([`FEATURE.md`](file:///Users/iq/AndroidStudioProjects/acceleration/hudhud_fm/docs/releases/v3.3.0/FCM/FEATURE.md)).
* **Timing**: Afternoon rest window (14:30 Sana'a time / UTC+3).
* **Target Topic**: `all_users` (deep-linking to `target_id: "data_saver"`).

### Trigger 3: Podcast & Commute Re-engagement (Day 5)
* **Goal**: Encourage offline/cached listening of podcast episodes on mobile data.
* **Format**: Short notification ([`SHORT.md`](file:///Users/iq/AndroidStudioProjects/acceleration/hudhud_fm/docs/releases/v3.3.0/FCM/SHORT.md)).
* **Timing**: Morning commute window (08:00 Sana'a time / UTC+3).
* **Target Topic**: `active_listeners`
