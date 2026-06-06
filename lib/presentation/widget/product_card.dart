import 'dart:io';
import 'package:flutter/material.dart';
import 'package:smartstock/presentation/widget/list_pro_menu.dart';
import '../../data/models/product.dart';
import '../../l10n/app_localizations.dart';

class ListTileProductScreen extends StatelessWidget {
  final Product product;
  final int clientId;

  const ListTileProductScreen({
    super.key,
    required this.product,
    required this.clientId,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // تعريف التواريخ
    final today = DateTime.now();
    final endDate = DateTime.tryParse(product.endDate);

    final todayDate = DateTime(today.year, today.month, today.day);
    final tomorrowDate = todayDate.add(const Duration(days: 1));
    final afterTomorrowDate = todayDate.add(const Duration(days: 2));

    final endDateNormalized = endDate != null
        ? DateTime(endDate.year, endDate.month, endDate.day)
        : null;

    // طباعة القيم للتحقق
    debugPrint('Product: ${product.name}, End Date: ${product.endDate}');

    // تحديد الألوان حسب حالة المنتج
    Color tileColor = Theme.of(context).colorScheme.surfaceContainerHighest; // اللون الافتراضي
    Color textColor = Theme.of(context).colorScheme.onSurface;

    if (endDateNormalized != null) {
      if (endDateNormalized.isBefore(todayDate)) {
        // المنتج انتهى قبل اليوم
        tileColor = Theme.of(context).colorScheme.outline;
        textColor = Theme.of(context).colorScheme.surface;
      } else if (endDateNormalized == todayDate) {
        // المنتج ينتهي اليوم
        tileColor = Theme.of(context).colorScheme.error;
        textColor = Theme.of(context).colorScheme.onError;
      } else if (endDateNormalized == tomorrowDate) {
        // المنتج ينتهي غدًا
        tileColor = Theme.of(context).colorScheme.errorContainer;
        textColor = Theme.of(context).colorScheme.onErrorContainer;
      } else if (endDateNormalized == afterTomorrowDate) {
        // المنتج ينتهي بعد غد
        tileColor = Theme.of(context).colorScheme.tertiaryContainer;
        textColor = Theme.of(context).colorScheme.onTertiaryContainer;
      }
    }

    return Container(
      margin: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: tileColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: _buildImage(),
        title: Text(
          product.name,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: textColor,
            fontSize: 16,
          ),
        ),
        subtitle: Text(
          '${l10n.typeLabel} ${product.type}\n'
              '${l10n.quantityLabel} ${product.quantity}\n'
              '${l10n.startDateLabel} ${product.startDate}\n'
              '${l10n.endDateLabel} ${product.endDate}',
          style: TextStyle(
            color: textColor,
            fontSize: 14,
          ),
        ),
        trailing: ListProMenu(
          product: product,
          clientId: clientId,
        ),
      ),
    );
  }

  Widget _buildImage() {
    if (product.image != null && File(product.image!).existsSync()) {
      return ClipOval(
        child: Image.file(
          File(product.image!),
          height: 50,
          width: 50,
          fit: BoxFit.cover,
        ),
      );
    } else {
      return const Icon(Icons.image_not_supported, size: 50);
    }
  }
}