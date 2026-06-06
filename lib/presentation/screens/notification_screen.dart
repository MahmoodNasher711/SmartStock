import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/cubit/notification_cubit.dart';
import '../../domain/cubit/notification_state.dart';
import '../../l10n/app_localizations.dart';
import 'package:intl/intl.dart';
import 'home.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  @override
  void initState() {
    super.initState();
    context.read<NotificationCubit>().loadNotifications();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.alerts, style: const TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.done_all),
            tooltip: 'Mark all as read',
            onPressed: () {
              context.read<NotificationCubit>().markAllAsRead();
            },
          )
        ],
      ),
      body: BlocBuilder<NotificationCubit, NotificationState>(
        builder: (context, state) {
          if (state is NotificationLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is NotificationError) {
            return Center(
              child: Text(
                'Error: ${state.message}',
                style: TextStyle(color: colorScheme.error),
              ),
            );
          } else if (state is NotificationLoaded) {
            final notifications = state.notifications;

            if (notifications.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.notifications_off_outlined, size: 64, color: colorScheme.outline),
                    const SizedBox(height: 16),
                    Text(
                      'No new notifications', // Replace with translation if available
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              );
            }

            return ListView.builder(
              itemCount: notifications.length,
              itemBuilder: (context, index) {
                final notif = notifications[index];
                final isUnread = notif.isRead == 0;
                final createdAt = DateTime.tryParse(notif.createdAt) ?? DateTime.now();
                
                IconData iconData;
                Color iconColor;

                switch (notif.type) {
                  case 'product_expired':
                    iconData = Icons.error_outline;
                    iconColor = colorScheme.error;
                    break;
                  case 'product_expiring_soon':
                    iconData = Icons.warning_amber_rounded;
                    iconColor = Colors.orange;
                    break;
                  case 'backup_success':
                    iconData = Icons.cloud_done_outlined;
                    iconColor = Colors.green;
                    break;
                  default:
                    iconData = Icons.notifications_active_outlined;
                    iconColor = colorScheme.primary;
                }

                return Dismissible(
                  key: Key(notif.id.toString()),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    color: colorScheme.errorContainer,
                    child: Icon(Icons.delete_outline, color: colorScheme.onErrorContainer),
                  ),
                  onDismissed: (direction) {
                    context.read<NotificationCubit>().deleteNotification(notif.id!);
                  },
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    tileColor: isUnread ? colorScheme.surfaceContainerHighest.withOpacity(0.5) : null,
                    leading: CircleAvatar(
                      backgroundColor: iconColor.withOpacity(0.15),
                      child: Icon(iconData, color: iconColor),
                    ),
                    title: Text(
                      notif.title,
                      style: TextStyle(
                        fontWeight: isUnread ? FontWeight.bold : FontWeight.normal,
                        color: isUnread ? colorScheme.onSurface : colorScheme.onSurfaceVariant,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text(
                          notif.body,
                          style: TextStyle(
                            color: isUnread ? colorScheme.onSurfaceVariant : colorScheme.outline,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          DateFormat.yMd().add_jm().format(createdAt),
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: colorScheme.primary,
                              ),
                        ),
                      ],
                    ),
                    trailing: isUnread
                        ? Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: colorScheme.primary,
                            ),
                          )
                        : null,
                    onTap: () {
                      if (isUnread) {
                        context.read<NotificationCubit>().markAsRead(notif.id!);
                      }
                      if (notif.payload != null) {
                        try {
                          final data = jsonDecode(notif.payload!);
                          if (data['route'] == 'alerts') {
                            Navigator.pushAndRemoveUntil(
                              context,
                              MaterialPageRoute(builder: (_) => const HomeScreen()),
                              (Route<dynamic> r) => false,
                            );
                          }
                        } catch (e) {
                          // Ignore
                        }
                      }
                    },
                  ),
                );
              },
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}
