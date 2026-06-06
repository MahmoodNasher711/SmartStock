import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../constant/string.dart';
import '../../data/models/product.dart';
import '../../domain/cubit/product_cubit.dart';
import '../../l10n/app_localizations.dart';
import 'add_product_dialog.dart';

class ListProMenu extends StatelessWidget {
  final Product product; // Accept the Product object to update or delete
  final int clientId; // Pass clientId as a parameter

  const ListProMenu({
    super.key,
    required this.product,
    required this.clientId,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      onSelected: (String value) async {
        if (value == 'Update') {
          // Mark update mode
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

          // Open the dialog to update the product
          await showDialog(
            context: context,
            builder: (context) {
              return AddProductDialog(
                clientId: clientId,
                product: product,
              );
            },
          );
        } else if (value == 'Delete') {
          final confirm = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: Text('تأكيد الحذف'),
              content: Text('هل أنت متأكد من حذف هذا المنتج؟ لا يمكن التراجع عن هذا الإجراء.'),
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

          if (confirm == true) {
            if (context.mounted) {
              BlocProvider.of<ProductCubit>(context).deleteProduct(
                id: product.id!,
                clientId: product.clientId,
              );
            }
          }
        }
      },
      itemBuilder: (BuildContext context) => [
        PopupMenuItem<String>(
          value: 'Update',
          child: Text(AppLocalizations.of(context)!.update),
        ),
        PopupMenuItem<String>(
          value: 'Delete',
          child: Text(AppLocalizations.of(context)!.delete),
        ),
      ],
    );
  }
}