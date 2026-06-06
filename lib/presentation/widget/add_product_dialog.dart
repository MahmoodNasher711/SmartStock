import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:smartstock/data/models/product.dart';
import 'package:smartstock/presentation/shared/component.dart';
import '../../constant/string.dart';
import '../../l10n/app_localizations.dart';
import '../screens/barcode_scanner_screen.dart';

class AddProductDialog extends StatefulWidget {
  final int clientId;
  final Product? product;

  const AddProductDialog({super.key, required this.clientId, this.product});

  @override
  _AddProductDialogState createState() => _AddProductDialogState();
}

class _AddProductDialogState extends State<AddProductDialog> {
  Product? product;

  @override
  void initState() {
    super.initState();
    product = widget.product?.copyWith();
    
    if (product == null) {
      // Clear global controllers when adding a new product
      nameProController.clear();
      typeController.clear();
      numberOfProductsController.clear();
      startDateController.clear();
      endDateController.clear();
      barcodeController.clear();
      selectedImage = null;
      isUpdate = false;
    }
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      setState(() {
        selectedImage = File(image.path);
      });
    }
  }

  Future<void> _selectDate(
      BuildContext context, TextEditingController controller) async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (pickedDate != null) {
      controller.text = DateFormat('yyyy-MM-dd').format(pickedDate);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isUpdate =
        widget.product != null; // Determine if it's an update operation
    final l10n = AppLocalizations.of(context)!;

    return AlertDialog(
      title: Text(
        isUpdate ? l10n.editProduct : l10n.createProduct,
      ),
      content: SingleChildScrollView(
        child: Form(
          key: formkeyp,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ElevatedButton(
                onPressed: _pickImage,
                child: Text(l10n.uploadImageOptional),
              ),
              const SizedBox(height: 10),
              selectedImage != null
                  ? Image.file(selectedImage!, height: 100, width: 100)
                  : const SizedBox(),
              const SizedBox(height: 16.0),
              TextFormField(
                controller: nameProController,
                decoration: InputDecoration(labelText: l10n.productName),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return l10n.pleaseEnterProductName;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16.0),
              TextFormField(
                controller: typeController,
                decoration: InputDecoration(labelText: l10n.productType),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return l10n.pleaseEnterProductType;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16.0),
              TextFormField(
                controller: numberOfProductsController,
                keyboardType: TextInputType.number,
                decoration:
                InputDecoration(labelText: l10n.numberOfProducts),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return l10n.pleaseEnterNumberOfProducts;
                  }
                  if (int.tryParse(value) == null || int.parse(value) <= 0) {
                    return l10n.pleaseEnterValidNumber;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16.0),
              TextFormField(
                controller: startDateController,
                readOnly: true,
                decoration: InputDecoration(
                  labelText: l10n.startDate,
                  prefixIcon: const Icon(Icons.calendar_today),
                ),
                onTap: () => _selectDate(context, startDateController),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return l10n.pleaseSelectStartDate;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16.0),
              TextFormField(
                controller: endDateController,
                readOnly: true,
                decoration: InputDecoration(
                  labelText: l10n.endDate,
                  prefixIcon: const Icon(Icons.calendar_today),
                ),
                onTap: () => _selectDate(context, endDateController),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return l10n.pleaseSelectEndDate;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16.0),
              TextFormField(
                controller: barcodeController,
                decoration: InputDecoration(
                  labelText: l10n.barcodeField,
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.qr_code_scanner),
                    onPressed: () async {
                      final result = await Navigator.push<String>(
                        context,
                        MaterialPageRoute(builder: (context) => const BarcodeScannerScreen()),
                      );
                      if (result != null) {
                        barcodeController.text = result;
                      }
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        buildProductButton(
          text: isUpdate ? l10n.update : l10n.save,
          context: context,
          product: product,
          clientId: widget.clientId,
        ),
      ],
    );
  }
}