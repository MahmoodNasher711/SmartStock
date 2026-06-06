import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../constant/app_config.dart';
import '../../domain/cubit/auth_cubit.dart';
import '../../domain/cubit/auth_state.dart';
import '../../domain/cubit/client_cubit.dart';
import '../../domain/cubit/locale_cubit.dart';
import '../../domain/cubit/product_cubit.dart';
import '../../domain/cubit/theme_cubit.dart';
import '../../l10n/app_localizations.dart';
import '../../data/database_operation/backup_service.dart';
import '../../util/notification_helper.dart';
import '../../util/background_task.dart';
import '../../data/repository/notification_repository.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _appVersion = AppConfig.fallbackVersion;
  final BackupRestoreService _backupService = BackupRestoreService();

  @override
  void initState() {
    super.initState();
    _loadAppVersion();
  }

  Future<void> _loadAppVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      if (mounted) {
        setState(() {
          _appVersion = '${info.version}+${info.buildNumber}';
        });
      }
    } catch (_) {}
  }

  void _showComingSoonDialog(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          icon: const Icon(Icons.build_circle_outlined, size: 48),
          title: Text(l10n.featureNotAvailableTitle),
          content: Text(
            l10n.featureNotAvailableMessage,
            textAlign: TextAlign.center,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(MaterialLocalizations.of(context).okButtonLabel),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.settings, style: const TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: BlocBuilder<LocaleCubit, LocaleState>(
        builder: (context, localeState) {
          return BlocBuilder<ThemeCubit, ThemeState>(
            builder: (context, themeState) {
              return ListView(
                padding: const EdgeInsetsDirectional.symmetric(horizontal: 20, vertical: 12),
                children: [
                  // ── Header Section ─────────────────────────────────────
                  _buildHeader(context, colorScheme, l10n),
                  const SizedBox(height: 24),

                  // ── Account Section ────────────────────────────────────
                  _SectionHeader(title: l10n.accountSection),
                  _buildAccountSection(context, colorScheme, l10n),
                  const SizedBox(height: 24),

                  // ── Appearance Section ─────────────────────────────────
                  _SectionHeader(title: l10n.appearanceSection),
                  _buildAppearanceSection(context, colorScheme, l10n, themeState, localeState),
                  const SizedBox(height: 24),

                  // ── Backup & Restore Section ───────────────────────────
                  _SectionHeader(title: l10n.dataManagement),
                  _buildBackupRestoreSection(context, colorScheme, l10n),
                  const SizedBox(height: 24),

                  // ── Application Section ────────────────────────────────
                  _SectionHeader(title: l10n.applicationSection),
                  _buildApplicationSection(context, colorScheme, l10n),
                  const SizedBox(height: 32),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildHeader(BuildContext context, ColorScheme colorScheme, AppLocalizations l10n) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainer,
            shape: BoxShape.circle,
          ),
          child: Image.asset(
            'assets/images/logo.png',
            height: 64,
            width: 64,
            color: colorScheme.primary,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          l10n.appName,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: colorScheme.onSurface,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          '${l10n.appVersion} $_appVersion',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
        ),
      ],
    );
  }

  Widget _buildAccountSection(BuildContext context, ColorScheme colorScheme, AppLocalizations l10n) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        String email = '';
        bool isVerified = false;

        if (state is AuthAuthenticated) {
          email = state.user.email ?? '';
          isVerified = true;
        } else if (state is AuthUnverified) {
          email = state.user.email ?? '';
          isVerified = false;
        }

        if (email.isEmpty) {
          return const SizedBox.shrink(); // Not logged in
        }

        return Card(
          elevation: 0,
          color: colorScheme.surfaceContainerLow,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: colorScheme.primaryContainer,
                      foregroundColor: colorScheme.onPrimaryContainer,
                      child: Text(email.isNotEmpty ? email[0].toUpperCase() : '?'),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            email,
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(
                                isVerified ? Icons.check_circle : Icons.error,
                                size: 16,
                                color: isVerified ? Colors.green : colorScheme.error,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                isVerified ? l10n.emailVerifiedSuccess : l10n.emailNotVerifiedYet,
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: isVerified ? Colors.green : colorScheme.error,
                                    ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (!isVerified) ...[
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        context.read<AuthCubit>().sendVerificationEmail();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(l10n.resendEmailSuccess)),
                        );
                      },
                      icon: const Icon(Icons.send),
                      label: Text(l10n.resendVerificationEmail),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: colorScheme.error,
                        side: BorderSide(color: colorScheme.error),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.tonalIcon(
                    onPressed: () {
                      context.read<AuthCubit>().signOut();
                    },
                    icon: const Icon(Icons.logout),
                    label: Text(l10n.signOut),
                    style: FilledButton.styleFrom(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAppearanceSection(BuildContext context, ColorScheme colorScheme, AppLocalizations l10n, ThemeState themeState, LocaleState localeState) {
    return Card(
      elevation: 0,
      color: colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Column(
        children: [
          // Theme Segmented Button
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.palette_outlined, color: colorScheme.primary),
                    const SizedBox(width: 16),
                    Text(l10n.theme, style: Theme.of(context).textTheme.titleMedium),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<ThemeMode>(
                    segments: [
                      ButtonSegment<ThemeMode>(
                        value: ThemeMode.light,
                        label: Text(l10n.lightMode),
                      ),
                      ButtonSegment<ThemeMode>(
                        value: ThemeMode.dark,
                        label: Text(l10n.darkMode),
                      ),
                      ButtonSegment<ThemeMode>(
                        value: ThemeMode.system,
                        label: Text(l10n.systemDefault),
                      ),
                    ],
                    selected: {themeState.themeMode},
                    onSelectionChanged: (Set<ThemeMode> newSelection) {
                      context.read<ThemeCubit>().changeTheme(newSelection.first);
                    },
                    showSelectedIcon: false,
                    style: SegmentedButton.styleFrom(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, indent: 16, endIndent: 16),
          // Language Segmented Button
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.translate, color: colorScheme.primary),
                    const SizedBox(width: 16),
                    Text(l10n.language, style: Theme.of(context).textTheme.titleMedium),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<String>(
                    segments: [
                      ButtonSegment<String>(
                        value: 'en',
                        label: Text(l10n.english),
                      ),
                      ButtonSegment<String>(
                        value: 'ar',
                        label: Text(l10n.arabic),
                      ),
                    ],
                    selected: {localeState.locale.languageCode},
                    onSelectionChanged: (Set<String> newSelection) {
                      context.read<LocaleCubit>().changeLanguage(newSelection.first);
                    },
                    style: SegmentedButton.styleFrom(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackupRestoreSection(BuildContext context, ColorScheme colorScheme, AppLocalizations l10n) {
    return Card(
      elevation: 0,
      color: colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Column(
        children: [
          ListTile(
            leading: Icon(Icons.backup_outlined, color: colorScheme.secondary),
            title: Text(l10n.backupData),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () async {
              final path = await _backupService.exportJson();
              if (path != null) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.backupSuccess), backgroundColor: Colors.green));
                }
                _backupService.shareFile(path);
              }
            },
            shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
          ),
          const Divider(height: 1, indent: 16, endIndent: 16),
          ListTile(
            leading: Icon(Icons.restore_outlined, color: colorScheme.secondary),
            title: Text(l10n.restoreData),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () => _handleRestoreFlow(context, l10n),
          ),
          const Divider(height: 1, indent: 16, endIndent: 16),
          ListTile(
            leading: Icon(Icons.table_view_outlined, color: colorScheme.secondary),
            title: Text(l10n.exportCsv),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () async {
              final path = await _backupService.exportCsv();
              if (path != null) {
                 _backupService.shareFile(path);
              }
            },
            shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(bottom: Radius.circular(20))),
          ),
        ],
      ),
    );
  }

  Future<void> _handleRestoreFlow(BuildContext context, AppLocalizations l10n) async {
    try {
      final backupData = await _backupService.pickAndValidateBackup();
      if (backupData != null) {
        final productsCount = backupData['productsCount'];
        final clientsCount = backupData['clientsCount'];
        
        if (!context.mounted) return;
        final bool? confirm = await showDialog<bool>(
          context: context,
          builder: (ctx) {
            return AlertDialog(
              title: Text(l10n.restoreSummaryTitle),
              content: Text(l10n.restoreSummaryContent(productsCount, clientsCount)),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  style: FilledButton.styleFrom(backgroundColor: Colors.red),
                  child: Text(l10n.proceed),
                ),
              ],
            );
          }
        );

        if (confirm == true) {
          final success = await _backupService.restoreFromJson(backupData);
          if (context.mounted) {
            if (success) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.restoreSuccess), backgroundColor: Colors.green));
              // Trigger reload for Global Dashboard and Clients
              context.read<ProductCubit>().fetchAllGlobalProducts();
              context.read<ClientCubit>().getAllClients();
            } else {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.invalidBackup), backgroundColor: Colors.red));
            }
          }
        }
      }
    } catch (e) {
      if (context.mounted) {
         ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.invalidBackup), backgroundColor: Colors.red));
      }
    }
  }

  Widget _buildApplicationSection(BuildContext context, ColorScheme colorScheme, AppLocalizations l10n) {
    return Card(
      elevation: 0,
      color: colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Column(
        children: [
          ListTile(
            leading: Icon(Icons.privacy_tip_outlined, color: colorScheme.tertiary),
            title: Text(l10n.privacyPolicy),
            trailing: const Icon(Icons.open_in_new, size: 16),
            onTap: () => _showComingSoonDialog(context),
            shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
          ),
          const Divider(height: 1, indent: 16, endIndent: 16),
          ListTile(
            leading: Icon(Icons.description_outlined, color: colorScheme.tertiary),
            title: Text(l10n.termsOfService),
            trailing: const Icon(Icons.open_in_new, size: 16),
            onTap: () => _showComingSoonDialog(context),
          ),
          const Divider(height: 1, indent: 16, endIndent: 16),
          ListTile(
            leading: Icon(Icons.info_outline, color: colorScheme.tertiary),
            title: Text(l10n.aboutSection),
            subtitle: Text(AppConfig.developerName),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              showAboutDialog(
                context: context,
                applicationName: l10n.appName,
                applicationVersion: _appVersion,
                applicationIcon: Image.asset('assets/images/logo.png', height: 48, width: 48),
                applicationLegalese: '© 2026 ${AppConfig.developerName}',
              );
            },
            shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(bottom: Radius.circular(20))),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    if (title.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 8, bottom: 12, top: 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
      ),
    );
  }
}
