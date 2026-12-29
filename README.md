# Notifyloop

**Notifyloop** is a Flutter Android booking, payment, and reminder management app designed for event professionals.

Built with Material Design 3, **Plus Jakarta Sans** typography, and a clean light palette featuring Navy (`#0B1B3F`), Purple (`#6247F5`), Pink (`#F472B6`), White (`#FFFFFF`), and soft background (`#F5F6FB`).

---

## APK Download & Release Links

- **Direct APK Download (v1.0.0):** [notifyloop-1.0.0.apk](https://github.com/Boomish08/Demo-App/raw/master/releases/notifyloop-1.0.0.apk)
- **APK in Repository:** [`releases/notifyloop-1.0.0.apk`](https://github.com/Boomish08/Demo-App/blob/master/releases/notifyloop-1.0.0.apk)
- **GitHub Releases:** [Boomish08/Demo-App Releases](https://github.com/Boomish08/Demo-App/releases)
- **Release Tag (`v1.0.0`):** [v1.0.0](https://github.com/Boomish08/Demo-App/releases/tag/v1.0.0)

### How to Install on Android
1. Download [`notifyloop-1.0.0.apk`](https://github.com/Boomish08/Demo-App/raw/master/releases/notifyloop-1.0.0.apk) on your Android device.
2. Open the downloaded `.apk` file from your browser or file manager.
3. If prompted, allow **Install unknown apps** for your browser or file manager.
4. Tap **Install** and launch **Notifyloop**.

---

## Features

- **Animated Splash & Onboarding:** Smooth navy-to-purple gradient splash screen and 3-step onboarding with **Skip** and **Get Started**.
- **Floating Bottom Navigation:** Polished floating white rounded bottom navigation bar (**Home**, **Bookings**, **Calendar**, **Settings**) anchored cleanly at the bottom of the screen.
- **Dashboard & Categories:** Navy-to-purple hero metrics (**Total bookings**, **Upcoming events**, **Outstanding**, **Collected**), quick shortcuts, empty-state guidance, and pastel category filters (**Wedding**, **Birthday**, **Corporate**, **Party**, **Other Services**).
- **Booking Management:** Rounded-card booking form with validated Flutter date pickers for event dates and payment deadlines, searchable booking list, and detailed booking view with edit and delete actions.
- **Payment Tracking & Status:** Payment history, recording additional payments, automatic balance calculation, and semantic status badges (**Paid**, **Partially Paid**, **Unpaid**, **Overdue**).
- **Monthly Calendar:** Visual monthly calendar with event and payment deadline markers and selected-date booking list.
- **In-App Pop-Up Alerts:** Pop-up alert notifications for upcoming events, payment deadlines, and overdue balances with configurable advance days, notification time, one-tap preview, and dismissal.
- **Backup & CSV Export:** Export bookings and payments as JSON, restore backups with confirmation, and export/share booking records as CSV.

---

## Project Structure

```text
lib/
├── core/        # Constants, Material 3 theme, reusable UI widgets & transitions
├── data/        # Local SharedPreferences storage & data models
├── features/    # Splash, Onboarding, Home, Bookings, Calendar, Settings
├── services/    # In-app alert & CSV export services
└── state/       # AppState ChangeNotifier
```

## Development & Verification

```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```
