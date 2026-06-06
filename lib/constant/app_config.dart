/// Centralized application configuration.
///
/// Keeps developer information, contact details, and other metadata
/// in one place so they can be updated without modifying widgets.
class AppConfig {
  AppConfig._(); // prevent instantiation

  // ── Branding ──────────────────────────────────────────────────────────
  static const String appName = 'SmartStock';

  // ── Developer / About ─────────────────────────────────────────────────
  static const String developerName = 'Nexus Team';
  static const String contactEmail = 'support@smartstock.com';

  // ── Version fallback (used only if package_info_plus fails) ──────────
  static const String fallbackVersion = '1.0.0';
}
