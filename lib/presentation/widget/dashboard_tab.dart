import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/cubit/client_cubit.dart';
import '../../domain/cubit/product_cubit.dart';
import '../../l10n/app_localizations.dart';
import '../../domain/cubit/notification_cubit.dart';
import '../../domain/cubit/notification_state.dart';
import '../screens/add_client_form.dart';
import '../screens/notification_screen.dart';
import 'add_product_dialog.dart';

class DashboardTab extends StatefulWidget {
  const DashboardTab({super.key});

  @override
  State<DashboardTab> createState() => _DashboardTabState();
}

class _DashboardTabState extends State<DashboardTab> {
  @override
  void initState() {
    super.initState();
    // Fetch data when dashboard loads
    context.read<ClientCubit>().getAllClients();
    context.read<ProductCubit>().fetchAllGlobalProducts();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            final clientCubit = context.read<ClientCubit>();
            final productCubit = context.read<ProductCubit>();
            await clientCubit.getAllClients();
            await productCubit.fetchAllGlobalProducts();
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(context, l10n, colorScheme),
                const SizedBox(height: 24),
                _buildTrafficStatusAndStats(context, l10n, colorScheme),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AppLocalizations l10n, ColorScheme colorScheme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.dashboardGreeting,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.appName,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
              ),
            ],
          ),
        ),
        Row(
          children: [
            IconButton.filledTonal(
              icon: const Icon(Icons.search),
              onPressed: () {
                // TODO: Implement Global Search
              },
            ),
            const SizedBox(width: 8),
            BlocBuilder<NotificationCubit, NotificationState>(
              builder: (context, state) {
                int unreadCount = 0;
                if (state is NotificationLoaded) {
                  unreadCount = state.unreadCount;
                }
                return Badge(
                  isLabelVisible: unreadCount > 0,
                  label: Text(unreadCount.toString()),
                  child: IconButton.filledTonal(
                    icon: const Icon(Icons.notifications_outlined),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const NotificationScreen(),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTrafficStatusAndStats(BuildContext context, AppLocalizations l10n, ColorScheme colorScheme) {
    return BlocBuilder<ClientCubit, ClientState>(
      builder: (context, clientState) {
        return BlocBuilder<ProductCubit, ProductState>(
          builder: (context, productState) {
            final clients = context.read<ClientCubit>().allClients;
            final products = context.read<ProductCubit>().allProducts;

            // Empty State (No clients and no products)
            if (clients.isEmpty && products.isEmpty && productState is GetProductLoaded) {
              return _buildEmptyState(context, l10n, colorScheme);
            }

            // Calculations for 3-Second Rule
            int expiredCount = 0;
            int expiringSoonCount = 0;
            final today = DateTime.now();

            for (var p in products) {
              final endDate = DateTime.tryParse(p.endDate);
              if (endDate != null) {
                final diff = endDate.difference(today).inDays;
                if (diff < 0) {
                  expiredCount++;
                } else if (diff <= 30) {
                  expiringSoonCount++;
                }
              }
            }

            // Determine Traffic Status Colors and Text
            Color statusColor;
            IconData statusIcon;
            String statusTitle;
            String statusMessage;

            if (expiredCount > 0) {
              statusColor = colorScheme.error;
              statusIcon = Icons.error_outline;
              statusTitle = l10n.dangerStatus;
              statusMessage = '$expiredCount ${l10n.expiredProducts}';
            } else if (expiringSoonCount > 0) {
              statusColor = Colors.orange; // Custom Warning Color
              statusIcon = Icons.warning_amber_rounded;
              statusTitle = l10n.warningStatus;
              statusMessage = '$expiringSoonCount ${l10n.expiringSoon}';
            } else {
              statusColor = Colors.green; // Custom Safe Color
              statusIcon = Icons.check_circle_outline;
              statusTitle = l10n.safeStatus;
              statusMessage = l10n.totalProducts;
            }

            return Column(
              children: [
                // 1. Traffic Light Card (Giant Status)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: statusColor.withValues(alpha: 0.3), width: 1.5),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(statusIcon, color: statusColor, size: 36),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              statusTitle,
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: statusColor,
                                  ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              statusMessage,
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: statusColor.withValues(alpha: 0.8),
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // 2. Statistics Grid
                GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _buildStatCard(
                      context: context,
                      title: l10n.totalProducts,
                      value: '${products.length}',
                      icon: Icons.inventory_2_outlined,
                      color: colorScheme.primary,
                      colorScheme: colorScheme,
                    ),
                    _buildStatCard(
                      context: context,
                      title: 'إجمالي العملاء', // Fallback for l10n.totalClients (ensure it's in arb, using string for now if not)
                      value: '${clients.length}',
                      icon: Icons.people_outline,
                      color: colorScheme.secondary,
                      colorScheme: colorScheme,
                    ),
                    _buildStatCard(
                      context: context,
                      title: l10n.expiringSoon,
                      value: '$expiringSoonCount',
                      icon: Icons.timer_outlined,
                      color: Colors.orange,
                      colorScheme: colorScheme,
                    ),
                    _buildStatCard(
                      context: context,
                      title: l10n.expiredProducts,
                      value: '$expiredCount',
                      icon: Icons.cancel_outlined,
                      color: colorScheme.error,
                      colorScheme: colorScheme,
                    ),
                  ],
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildStatCard({
    required BuildContext context,
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required ColorScheme colorScheme,
  }) {
    return Card(
      elevation: 0,
      color: colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 28),
            const Spacer(),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onSurface,
                  ),
            ),
            Text(
              title,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, AppLocalizations l10n, ColorScheme colorScheme) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inventory_2_outlined, size: 80, color: colorScheme.primary.withValues(alpha: 0.5)),
          const SizedBox(height: 24),
          Text(
            'مخزنك آمن ومرتب!',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'دَعنا نبدأ في حماية منتجاتك من التلف. قم بإضافة أول عميل لك الآن.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AddClientForm(client: null)),
              );
            },
            icon: const Icon(Icons.person_add_alt),
            label: Text(l10n.addClient),
          ),
        ],
      ),
    );
  }

}
