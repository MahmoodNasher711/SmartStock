import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/cubit/product_cubit.dart';
import '../../l10n/app_localizations.dart';
import '../../util/pdf_service.dart';
import '../shared/component.dart';
import '../widget/add_product_dialog.dart';
import '../widget/product_card.dart';

class ShowProductsScreen extends StatefulWidget {
  final int clientId; // Receive clientId as a parameter
  final String clientName; // Receive clientName as a parameter

  const ShowProductsScreen({
    super.key,
    required this.clientId,
    required this.clientName, // Add clientName here
  });

  @override
  _ShowProductsScreenState createState() => _ShowProductsScreenState();
}

class _ShowProductsScreenState extends State<ShowProductsScreen> {
  @override
  Widget build(BuildContext context) {
    ProductCubit cubit = BlocProvider.of<ProductCubit>(context);
    final l10n = AppLocalizations.of(context)!;

    return BlocConsumer<ProductCubit, ProductState>(
      listener: (context, state) {
        if (state is CreateProductLoaded) {
          showMessage(
            context: context,
            content: Text(
              l10n.savedSuccessfully,
              style: TextStyle(fontSize: 18, color: Theme.of(context).colorScheme.primary),
            ),
            color: Theme.of(context).colorScheme.primaryContainer,
          );
        } else if (state is CreateProductFailed) {
          showMessage(
            context: context,
            content: Text(
              l10n.saveFailed,
              style: TextStyle(fontSize: 18, color: Theme.of(context).colorScheme.error),
            ),
            color: Theme.of(context).colorScheme.errorContainer,
          );
        } else if (state is UpdateProductLoaded) {
          showMessage(
            context: context,
            content: Text(
              l10n.updatedSuccessfully,
              style: TextStyle(fontSize: 18, color: Theme.of(context).colorScheme.primary),
            ),
            color: Theme.of(context).colorScheme.primaryContainer,
          );
        } else if (state is DeleteProductLoaded) {
          showMessage(
            context: context,
            content: Text(
              l10n.deletedSuccessfully,
              style: TextStyle(fontSize: 18, color: Theme.of(context).colorScheme.primary),
            ),
            color: Theme.of(context).colorScheme.primaryContainer,
          );
        }
      },
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            title: Text(widget.clientName), // Display the client's name
            centerTitle: true,
            //backgroundColor: Color(0xFF0D47A1),
            actions: [
              IconButton(
                icon: const Icon(Icons.share),
                tooltip: l10n.exportAsPdf,
                onPressed: () {
                  PDFService.generateAndSharePDF(
                    clientName: widget.clientName,
                    products: cubit.allProducts,
                  );
                },
              ),
            ],

          ),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: cubit.allProducts.isNotEmpty
                ? ListView.builder(
              itemCount: cubit.allProducts.length,
              itemBuilder: (context, index) {
                return ListTileProductScreen(
                  product: cubit.allProducts[index],
                  clientId: widget.clientId,
                );
              },
            )
                : Center(
              child: Text(
                l10n.noData,
                style: TextStyle(fontSize: 18, color: Theme.of(context).colorScheme.onSurfaceVariant),
              ),
            ),
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) {
                  return AddProductDialog(
                    clientId: widget.clientId,
                  );
                },
              );
            },
            tooltip: l10n.add,
            child: const Icon(Icons.add),
          ),
        );
      },
    );
  }
}