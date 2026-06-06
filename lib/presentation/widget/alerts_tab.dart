import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dart:io';
import 'package:intl/intl.dart';
import '../../data/models/product.dart';
import '../../domain/cubit/product_cubit.dart';
import '../../l10n/app_localizations.dart';
import '../../constant/string.dart';
import 'add_product_dialog.dart';

enum AlertFilter { all, expired, expiringSoon }

class AlertsTab extends StatefulWidget {
  const AlertsTab({super.key});

  @override
  State<AlertsTab> createState() => _AlertsTabState();
}

class _AlertsTabState extends State<AlertsTab> {
  AlertFilter _currentFilter = AlertFilter.all;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        title: Text(l10n.alerts, style: const TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: false,
      ),
      body: SafeArea(
        child: BlocBuilder<ProductCubit, ProductState>(
          builder: (context, state) {
            final allProducts = context.read<ProductCubit>().allProducts;

            // Compute Lists
            final expired = <Product>[];
            final expiringSoon = <Product>[];
            final today = DateTime.now();

            for (var p in allProducts) {
              final endDate = DateTime.tryParse(p.endDate);
              if (endDate != null) {
                final diff = endDate.difference(today).inDays;
                if (diff < 0) {
                  expired.add(p);
                } else if (diff <= 30) {
                  expiringSoon.add(p);
                }
              }
            }

            // Priority Sorting
            expired.sort((a, b) {
              final aDate = DateTime.tryParse(a.endDate) ?? today;
              final bDate = DateTime.tryParse(b.endDate) ?? today;
              return aDate.compareTo(bDate); // Older first (most negative)
            });

            expiringSoon.sort((a, b) {
              final aDate = DateTime.tryParse(a.endDate) ?? today;
              final bDate = DateTime.tryParse(b.endDate) ?? today;
              return aDate.compareTo(bDate); // Closest to today first
            });

            if (expired.isEmpty && expiringSoon.isEmpty && state is GetProductLoaded) {
              return _buildEmptyState(context, l10n, colorScheme);
            }

            // Determine which list to show based on filter
            List<Product> displayList = [];
            if (_currentFilter == AlertFilter.all) {
              displayList = [...expired, ...expiringSoon];
            } else if (_currentFilter == AlertFilter.expired) {
              displayList = expired;
            } else {
              displayList = expiringSoon;
            }

            Product? mostCritical = expired.isNotEmpty ? expired.first : (expiringSoon.isNotEmpty ? expiringSoon.first : null);

            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSummary(context, l10n, colorScheme, expired.length, expiringSoon.length, mostCritical),
                        const SizedBox(height: 24),
                        _buildFilterSegments(l10n, colorScheme),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final product = displayList[index];
                      return _buildAlertCard(context, product, l10n, colorScheme, today);
                    },
                    childCount: displayList.length,
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 16)),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildSummary(BuildContext context, AppLocalizations l10n, ColorScheme colorScheme, int expiredCount, int expiringSoonCount, Product? critical) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: colorScheme.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.alertSummary, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildSummaryStat(context, colorScheme.error, Icons.error_outline, expiredCount.toString(), l10n.expiredAlerts),
              Container(width: 1, height: 40, color: colorScheme.outlineVariant),
              _buildSummaryStat(context, Colors.orange, Icons.warning_amber, expiringSoonCount.toString(), l10n.expiringSoonAlerts),
            ],
          ),
          if (critical != null) ...[
            const SizedBox(height: 16),
            Divider(color: colorScheme.outlineVariant.withValues(alpha: 0.5)),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.local_fire_department, size: 20, color: colorScheme.error),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${l10n.mostCritical}: ${critical.name}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600, color: colorScheme.onSurface),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            )
          ]
        ],
      ),
    );
  }

  Widget _buildSummaryStat(BuildContext context, Color color, IconData icon, String value, String label) {
    return Column(
      children: [
        Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 8),
            Text(value, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, color: color)),
          ],
        ),
        const SizedBox(height: 4),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }

  Widget _buildFilterSegments(AppLocalizations l10n, ColorScheme colorScheme) {
    return SizedBox(
      width: double.infinity,
      child: SegmentedButton<AlertFilter>(
        segments: [
          ButtonSegment(value: AlertFilter.all, label: Text(l10n.allAlerts)),
          ButtonSegment(value: AlertFilter.expired, label: Text(l10n.danger)),
          ButtonSegment(value: AlertFilter.expiringSoon, label: Text(l10n.warning)),
        ],
        selected: {_currentFilter},
        onSelectionChanged: (Set<AlertFilter> newSelection) {
          setState(() {
            _currentFilter = newSelection.first;
          });
        },
        style: SegmentedButton.styleFrom(
          selectedForegroundColor: colorScheme.onPrimary,
          selectedBackgroundColor: colorScheme.primary,
        ),
      ),
    );
  }

  Widget _buildAlertCard(BuildContext context, Product product, AppLocalizations l10n, ColorScheme colorScheme, DateTime today) {
    final endDate = DateTime.tryParse(product.endDate) ?? today;
    final diffDays = endDate.difference(today).inDays;
    
    final bool isExpired = diffDays < 0;
    
    // Balanced UX Colors as requested
    final Color cardColor = isExpired ? colorScheme.errorContainer : colorScheme.tertiaryContainer;
    final Color onCardColor = isExpired ? colorScheme.onErrorContainer : colorScheme.onTertiaryContainer;
    final IconData statusIcon = isExpired ? Icons.cancel : Icons.access_time_filled;
    final String statusMessage = isExpired 
        ? l10n.expiredDaysAgo(diffDays.abs().toString()) 
        : l10n.expiringInDays(diffDays.toString());

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 0,
      color: cardColor.withValues(alpha: 0.6), // Soften the container colors slightly
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(statusIcon, color: onCardColor, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: onCardColor,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        statusMessage,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: onCardColor.withValues(alpha: 0.9),
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.end,
              children: [
                _buildActionBtn(context, Icons.edit_outlined, l10n.edit, onCardColor, () async {
                  isUpdate = true;
                  product.id = product.id;
                  product.clientId = product.clientId;
                  nameProController.text = product.name;
                  typeController.text = product.type;
                  selectedImage = product.image != null ? File(product.image!) : null;
                  numberOfProductsController.text = product.quantity.toString();
                  startDateController.text = product.startDate;
                  endDateController.text = product.endDate;
                  barcodeController.text = product.barcode ?? '';

                  await showDialog(
                    context: context,
                    builder: (context) {
                      return AddProductDialog(
                        clientId: product.clientId,
                        product: product,
                      );
                    },
                  );
                }),
                _buildActionBtn(context, Icons.update, l10n.updateExpiry, onCardColor, () async {
                  final DateTime? pickedDate = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime.now(),
                    lastDate: DateTime(2100),
                  );

                  if (pickedDate != null && context.mounted) {
                    final newDate = DateFormat('yyyy-MM-dd').format(pickedDate);
                    BlocProvider.of<ProductCubit>(context).updateProduct(
                      product: product.copyWith(
                        endDate: newDate,
                      ),
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('تم تحديث الصلاحية بنجاح!')),
                    );
                  }
                }),
                _buildActionBtn(context, Icons.delete_outline, l10n.delete, onCardColor, () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('تأكيد الحذف'),
                      content: const Text('هل أنت متأكد من حذف هذا المنتج؟ لا يمكن التراجع عن هذا الإجراء.'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, false),
                          child: Text(AppLocalizations.of(context)!.cancel),
                        ),
                        FilledButton(
                          onPressed: () => Navigator.pop(ctx, true),
                          style: FilledButton.styleFrom(backgroundColor: Colors.red),
                          child: Text(AppLocalizations.of(context)!.delete),
                        ),
                      ],
                    ),
                  );

                  if (confirm == true && context.mounted) {
                    BlocProvider.of<ProductCubit>(context).deleteProduct(
                      id: product.id!,
                      clientId: product.clientId,
                    );
                  }
                }),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _buildActionBtn(BuildContext context, IconData icon, String label, Color color, VoidCallback onTap) {
    return FilledButton.tonalIcon(
      onPressed: onTap,
      icon: Icon(icon, size: 16, color: color),
      label: Text(label, style: TextStyle(color: color, fontSize: 12)),
      style: FilledButton.styleFrom(
        backgroundColor: color.withValues(alpha: 0.1),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        minimumSize: const Size(0, 36),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, AppLocalizations l10n, ColorScheme colorScheme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.green.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_circle, size: 80, color: Colors.green),
            ),
            const SizedBox(height: 24),
            Text(
              l10n.noAlertsTitle,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold, color: Colors.green),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.noAlertsDesc,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
