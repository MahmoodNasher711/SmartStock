# SmartStock 📦

<p align="center">
  <img src="screenshots/logo.png" width="180">
</p>

<h1 align="center">SmartStock</h1>

<p align="center">
Smart Inventory Assistant
</p>

**SmartStock** is an advanced, localized, and intelligent inventory and product expiration management application built with **Flutter**. It allows businesses and individuals to track products, manage clients, scan barcodes, and receive smart automated notifications before products expire.

---

## 🎯 Features

- **Global Dashboard**: Track overall statistics, recently added products, and expiring items across all clients.
- **Client Management**: Create, update, and delete client profiles easily.
- **Inventory Tracking**: Add products with detailed information (Name, Type, Quantity, Start Date, End Date).
- **Barcode Scanner**: Quickly add or search for products using the built-in camera barcode scanner.
- **Smart Notification System**: 
  - Background scanning for expiring products (Runs every 24 hours).
  - *Expiring Soon* alerts (Once).
  - *Expired* alerts (Daily Reminders).
  - Built-in Notification Center to view notification history.
- **Backup & Restore**: Export your database to a secure JSON file and restore it effortlessly with robust rollback protection.
- **PDF Export & Share**: Generate professional PDF reports of a client's inventory and share them instantly.
- **Localization**: Full support for Arabic (RTL) and English (LTR).
- **Dark & Light Mode**: Seamless theme switching with persistent settings.
- **Offline First**: Uses local SQLite database for maximum privacy and zero latency.

---

## 📱 Screenshots


| Splash Screen | Dashboard | Inventory |
|:---:|:---:|:---:|
| ![Splash](screenshots/splash.png) | ![Dashboard](screenshots/dashboard.png) | ![Inventory](screenshots/inventory.png) |

| Alerts Center | Barcode Scanner | Settings |
|:---:|:---:|:---:|
| ![Alerts](screenshots/alerts.png) | ![Scanner](screenshots/scanner.png) | ![Settings](screenshots/settings.png) |

---

## 🛠️ Tech Stack

- **Framework**: [Flutter](https://flutter.dev/)
- **State Management**: `flutter_bloc`
- **Database**: `sqflite` (Native SQLite)
- **Background Tasks**: `workmanager`
- **Local Notifications**: `flutter_local_notifications`
- **Localization**: `flutter_localizations`
- **Barcode Scanning**: `mobile_scanner`
- **File Management**: `file_picker`, `path_provider`, `share_plus`
- **PDF Generation**: `pdf`

---

## 🏗️ Architecture Overview

SmartStock uses a **Feature-First / Layered Architecture** using **Cubit/BLoC**:
- `lib/data/`: Models, Local Database (SQLite), Repositories, and Backup Services.
- `lib/domain/`: Cubits for State Management (Theme, Locale, Products, Clients).
- `lib/presentation/`: Screens, Shared Widgets, and UI Components.
- `lib/util/`: Background Task definitions, Notification Helpers, and PDF generators.
- `lib/l10n/`: Localization `.arb` files.

---

## 🚀 Installation & Running

### Prerequisites
- Flutter SDK `^3.12.0` or higher
- Android Studio / VS Code
- A connected Android/iOS device or Emulator

### Steps
1. **Clone the repository:**
   ```bash
   git clone https://github.com/MahmoodNasher711/SmartStock.git
   cd smartstock
   ```

2. **Install dependencies:**
   ```bash
   flutter pub get
   ```

3. **Run the app:**
   ```bash
   flutter run
   ```

---

## 📦 Building APK/AAB

To build the project for a production release, run:

**For APK (Android Direct Install):**
```bash
flutter build apk --release
```
*The file will be located at `build/app/outputs/flutter-apk/app-release.apk`*

**For AAB (Google Play Store):**
```bash
flutter build appbundle --release
```
*The file will be located at `build/app/outputs/bundle/release/app-release.aab`*

> **Note:** Ensure you configure your `keystore` and `proguard-rules.pro` before distributing to Google Play.

---

## 🛡️ Backup & Restore System
SmartStock utilizes a transactional SQLite architecture for its Backup/Restore operations. When restoring data from a JSON backup, the system uses a secure `db.transaction`. If the imported data is corrupted, the database automatically performs a **Rollback**, guaranteeing zero data loss of your current state.

---

## 🗺️ Roadmap & Future Plans
- [ ] Implement Global App Search.
- [ ] Add Advanced Data Filtering in Inventory.
- [ ] Integrate Cloud Sync (Firebase Firestore).
- [ ] Add Flashlight Toggle to Barcode Scanner.

---

## 📄 License
This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
