<p align="center">
  <img src="assets/icon/icon.png" width="96" alt="Innerweather logo">
</p>

<h1 align="center">Innerweather</h1>

<p align="center">
  <b>Keep an eye on your inner weather – a calm daily check-in for body, mind and faith.</b><br>
  Private, offline and no account needed.
</p>

<p align="center">
  <img src="docs/screenshots/heute.png" width="260" alt="Daily check-in">
  &nbsp;&nbsp;
  <img src="docs/screenshots/uebersicht.png" width="260" alt="Monthly overview">
</p>

## What is Innerweather?

Innerweather helps you capture how you feel in about a minute a day – and spot patterns over time: When do you feel
good, what weighs on you, and how are sleep, mood and symptoms connected?

## Features

- **Daily check-in** – mood from 1 to 5, sleep, meals, feelings and gratitude
- **Physical & emotional** – symptoms like panic, stress or inner restlessness, with time of day and trigger
- **Period** (optional) – log intensity and symptoms
- **Faith** (optional) – Bible verse of the day and prayer requests
- **Monthly calendar** – every day in the colour of its mood
- **Weekly and monthly overview** – the essentials at a glance, details when you expand them
- **Trusted friends** – keep track of when to get in touch with whom again, including birthdays
- **Reminder** – an optional daily notification for your check-in
- **German & English**

## Your data belongs to you

- Everything stays **on your phone** – no cloud, no account, no ads, no tracking
- No automatic cloud backup by Android or iCloud
- Backups only when you want them: export as a ZIP file and restore it on a new phone

Details are in the [privacy policy](docs/datenschutz.md) (German).

## Install (Android)

1. Download the latest `app-release.apk` from [**Releases**](../../releases).
2. Open the file on your phone. The first time, Android asks whether to allow installing from this source – confirm
   once.
3. Done. Updates are installed the same way; your entries are kept.

> There is currently no iOS version available for download.

---

### Storage

- Days, prayer requests and trusted friends: SQLite database `innerweather.db` in the app's private folder
- Settings (profile, language, reminder, start of day): `shared_preferences`
- No cloud backup (Android: `allowBackup=false`; iOS: database folder excluded from iCloud backup)
- Manual backup via export/restore as a ZIP file (unencrypted); the app reminds you every 30 days
- Failed writes are shown and retried; restoring runs in a single transaction
