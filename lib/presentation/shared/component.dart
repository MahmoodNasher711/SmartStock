import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../constant/string.dart';
import '../../data/models/clients.dart';
import '../../data/models/product.dart';
import '../../domain/cubit/client_cubit.dart';
import '../../domain/cubit/product_cubit.dart';

void showMessage(
    {required BuildContext context,
      required Widget content,
      required Color color}) {
  var snackBar = SnackBar(
    margin: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
    backgroundColor: color,
    behavior: SnackBarBehavior.floating,
    content: content,
  );
  ScaffoldMessenger.of(context).showSnackBar(snackBar);
}

ElevatedButton buildButton(
    {required String text, required BuildContext context, Client? client}) {
  void clear() {
    isUpdate = false;
    nameController.clear();
    companyController.clear();
  }
  return ElevatedButton(
    onPressed: () {
      if (globalKey.currentState!.validate()) {
        final currentDate = DateFormat('yyyy-MM-dd').format(DateTime.now());

        try {
          Navigator.pop(context);
          if (isUpdate) {
            BlocProvider.of<ClientCubit>(context).updateClient(
              client: Client(
                id: client!.id,
                name: nameController.text,
                company: companyController.text,
                date: currentDate,
              ),
            );
          } else {
            BlocProvider.of<ClientCubit>(context).insertClient(
                client: Client(
                  name: nameController.text,
                  company: companyController.text,
                  date: currentDate,
                ));
          }
          // Removed print
          clear();
        } catch (e) {
          // Ignore
        }
      }
    },
    child: Text(text),
  );
}

ElevatedButton buildProductButton({
  required String text,
  required BuildContext context,
  required int clientId, // Add clientId as a parameter
  Product? product,
}) {
  void clear() {
    isUpdate = false;
    selectedImage = null;
    nameProController.clear();
    typeController.clear();
    numberOfProductsController.clear();
    startDateController.clear();
    endDateController.clear();
    barcodeController.clear();
  }
  return ElevatedButton(
    onPressed: () {
      if (formkeyp.currentState!.validate()) {
        try {
          Navigator.pop(context);
          if (product != null) {
            BlocProvider.of<ProductCubit>(context).updateProduct(
              product: product.copyWith(
                name: nameProController.text.trim(),
                type: typeController.text.trim(),
                image: selectedImage?.path,
                quantity: int.parse(numberOfProductsController.text.trim()),
                startDate: startDateController.text.trim(),
                endDate: endDateController.text.trim(),
                barcode: barcodeController.text.trim().isEmpty ? null : barcodeController.text.trim(),
              ),
            );
          } else {
            BlocProvider.of<ProductCubit>(context).insertProduct(
              product: Product(
                clientId: clientId,
                name: nameProController.text.trim(),
                type: typeController.text.trim(),
                image: selectedImage?.path,
                quantity: int.parse(numberOfProductsController.text.trim()),
                startDate: startDateController.text.trim(),
                endDate: endDateController.text.trim(),
                barcode: barcodeController.text.trim().isEmpty ? null : barcodeController.text.trim(),
              ),
            );
          }
          clear();
        } catch (e) {
          // Ignore
        }
      }
    },
    child: Text(text),
  );
}