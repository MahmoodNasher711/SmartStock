import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/product.dart';
import '../../domain/cubit/product_cubit.dart';
import '../../domain/cubit/client_cubit.dart';
import '../../data/models/clients.dart';
import '../../l10n/app_localizations.dart';
import '../screens/barcode_scanner_screen.dart';
import 'add_product_dialog.dart';
import '../../constant/string.dart';
import 'dart:io';

class InventoryTab extends StatefulWidget {
  const InventoryTab({super.key});

  @override
  State<InventoryTab> createState() => _InventoryTabState();
}

class _InventoryTabState extends State<InventoryTab> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        title: Text(l10n.inventory, style: const TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () {
              // TODO: Future Filters
            },
          )
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            _buildSearchBar(l10n, colorScheme),
            Expanded(
              child: BlocBuilder<ProductCubit, ProductState>(
                builder: (context, state) {
                  final allProducts = context.read<ProductCubit>().allProducts;
                  
                  if (allProducts.isEmpty && state is GetProductLoaded) {
                    return _buildEmptyState(context, l10n, colorScheme);
                  }

                  // Apply search filter
                  final filteredProducts = allProducts.where((p) {
                    final query = _searchQuery.toLowerCase();
                    final nameMatches = p.name.toLowerCase().contains(query);
                    final barcodeMatches = p.barcode?.toLowerCase().contains(query) ?? false;
                    return nameMatches || barcodeMatches;
                  }).toList();

                  if (filteredProducts.isEmpty && allProducts.isNotEmpty) {
                    return Center(
                      child: Text(
                        'لا توجد نتائج مطابقة', 
                        style: TextStyle(color: colorScheme.onSurfaceVariant)
                      )
                    ); 
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    itemCount: filteredProducts.length,
                    itemBuilder: (context, index) {
                      return _buildProductCard(context, filteredProducts[index], l10n, colorScheme);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar(AppLocalizations l10n, ColorScheme colorScheme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: TextField(
        controller: _searchController,
        onChanged: (value) {
          setState(() {
            _searchQuery = value;
          });
        },
        decoration: InputDecoration(
          hintText: l10n.searchProducts,
          prefixIcon: const Icon(Icons.search),
          suffixIcon: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_searchQuery.isNotEmpty)
                IconButton(
                  icon: const Icon(Icons.clear, size: 20),
                  onPressed: () {
                    _searchController.clear();
                    setState(() {
                      _searchQuery = '';
                    });
                  },
                ),
              IconButton(
                icon: const Icon(Icons.qr_code_scanner),
                onPressed: () async {
                  final result = await Navigator.push<String>(
                    context,
                    MaterialPageRoute(builder: (context) => const BarcodeScannerScreen()),
                  );
                  if (result != null) {
                    _searchController.text = result;
                    setState(() {
                      _searchQuery = result;
                    });
                  }
                },
              ),
            ],
          ),
          filled: true,
          fillColor: colorScheme.surfaceContainerHighest,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 0),
        ),
      ),
    );
  }

  Widget _buildProductCard(BuildContext context, Product product, AppLocalizations l10n, ColorScheme colorScheme) {
    // Calculate Status
    int diffDays = 999;
    final endDate = DateTime.tryParse(product.endDate);
    if (endDate != null) {
      diffDays = endDate.difference(DateTime.now()).inDays;
    }

    Color statusColor;
    String statusText;
    
    if (diffDays < 0) {
      statusColor = colorScheme.error;
      statusText = l10n.danger;
    } else if (diffDays <= 30) {
      statusColor = Colors.orange;
      statusText = l10n.warning;
    } else {
      statusColor = Colors.green;
      statusText = l10n.safe;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      color: colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: colorScheme.onSurface,
                            ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(Icons.inventory_2_outlined, size: 16, color: colorScheme.onSurfaceVariant),
                          const SizedBox(width: 4),
                          Text(
                            '${l10n.quantityLbl}${product.quantity}',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
                          ),
                          const SizedBox(width: 16),
                          Icon(Icons.business, size: 16, color: colorScheme.onSurfaceVariant), // Changed to client icon
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              _getClientName(context, product.clientId, l10n),
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                // Status Chip
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: statusColor.withValues(alpha: 0.3)),
                  ),
                  child: Text(
                    statusText,
                    style: TextStyle(color: statusColor, fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Divider(color: colorScheme.outlineVariant.withValues(alpha: 0.5)),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildActionBtn(context, Icons.edit_outlined, l10n.edit, colorScheme.primary, () async {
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
                _buildActionBtn(context, Icons.delete_outline, l10n.delete, colorScheme.error, () async {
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

  String _getClientName(BuildContext context, int clientId, AppLocalizations l10n) {
    try {
      final clients = context.read<ClientCubit>().allClients;
      final client = clients.firstWhere((c) => c.id == clientId);
      return client.name.isNotEmpty ? client.name : (client.company.isNotEmpty ? client.company : 'عميل غير معروف');
    } catch (e) {
      return 'عميل غير معروف';
    }
  }

  Widget _buildActionBtn(BuildContext context, IconData icon, String label, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 4),
            Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w500, fontSize: 14)),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, AppLocalizations l10n, ColorScheme colorScheme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inventory_2_outlined, size: 100, color: colorScheme.primary.withValues(alpha: 0.2)),
            const SizedBox(height: 24),
            Text(
              l10n.emptyInventoryTitle,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.emptyInventoryDesc,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
