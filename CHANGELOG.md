# Changelog

All notable changes to the **SmartStock** project will be documented in this file.

## [1.2.0] - 2026-06-06

### Added
- **Smart Notification System**: Fully automated background scans using `workmanager` to check for expiring and expired products.
- **Notification Deduplication Logic**: Added a robust system to prevent notification spam (Expiring Soon fires once, Expired fires daily).
- **Notification Center**: A new UI screen accessible from the AppBar to view the history of all triggered notifications.
- **Transactional Backup & Restore**: Improved the database restore logic to use an atomic `transaction()`, guaranteeing data rollback if a backup file is corrupted.

### Changed
- Refactored Background Task execution to remove debug commands and ensure `Release` stability.
- Migrated deprecated `Share.shareXFiles` to `SharePlus.instance.share`.
- Updated `pdf_service` to dynamically handle image loading via the `http` package.
- Cleaned the production environment by removing excessive diagnostic `print()` statements and replacing necessary ones with the `logger` package.

### Fixed
- Fixed an issue where restoring from a corrupted JSON file would clear the existing database without recovering the original data.
- Fixed a compilation error caused by empty `catch` blocks returning `null`.
- Replaced deprecated `isInDebugMode` in WorkManager configuration.

---

## [1.1.0] - 2026-06-01

### Added
- **Barcode Scanner Integration**: Built an in-app barcode scanner using `mobile_scanner` to fetch product data quickly.
- **Dark Mode & Light Mode**: Complete visual overhaul supporting system theme and manual theme overriding via `ThemeCubit`.
- **Localization Enhancements**: Full support for Arabic (RTL) and English (LTR).

### Changed
- UI restructuring to add the `Alerts` tab in the main navigation.
- Dashboard optimization to dynamically fetch the latest overall statistics.

---

## [1.0.0] - 2026-05-20

### Added
- Initial release of **SmartStock**.
- Core feature: Client Management (Add, Update, Delete Clients).
- Core feature: Product Management (Add, Update, Delete Products with expiration dates).
- Core feature: Local Database Architecture (`sqflite`).
- Core feature: Generate and export basic PDF Reports.
- Core feature: Manual JSON / CSV Backup functionality.
