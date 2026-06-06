import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartstock/domain/cubit/product_cubit.dart';
import 'package:smartstock/presentation/screens/add_client_products.dart';
import '../../domain/cubit/client_cubit.dart';
import '../../data/models/clients.dart';
import '../../l10n/app_localizations.dart';
import '../../constant/string.dart';
import '../screens/add_client_form.dart';

class ClientCard extends StatelessWidget {
  final Client client;

  const ClientCard({super.key, required this.client});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    
    // Get product count from ProductCubit
    final allProducts = context.watch<ProductCubit>().allProducts;
    final productCount = allProducts.where((p) => p.clientId == client.id).length;

    return Card(
      margin: const EdgeInsets.only(bottom: 16.0),
      elevation: 0,
      color: colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colorScheme.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          BlocProvider.of<ProductCubit>(context).getAllProducts(client.id!);
          showDialog(
            context: context,
            builder: (BuildContext context) {
              return ShowProductsScreen(
                clientId: client.id!,
                clientName: client.name,
              );
            },
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: colorScheme.primaryContainer,
                    backgroundImage: client.imageUrl != null
                        ? FileImage(File(client.imageUrl!))
                        : const AssetImage('assets/images/noProfile.png') as ImageProvider,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          client.name.isNotEmpty ? client.name : l10n.noName,
                          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(Icons.business, size: 14, color: colorScheme.onSurfaceVariant),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                client.company.isNotEmpty ? client.company : l10n.notSpecified,
                                style: textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildInfoChip(
                    context, 
                    icon: Icons.inventory_2_outlined, 
                    label: '$productCount ${l10n.products}',
                    color: colorScheme.secondary,
                    backgroundColor: colorScheme.secondaryContainer,
                  ),
                  _buildInfoChip(
                    context, 
                    icon: Icons.calendar_today_outlined, 
                    label: client.date,
                    color: colorScheme.tertiary,
                    backgroundColor: colorScheme.tertiaryContainer,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Divider(height: 1),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildActionBtn(context, Icons.info_outline, l10n.details, colorScheme.primary, () {
                    BlocProvider.of<ProductCubit>(context).getAllProducts(client.id!);
                    showDialog(
                      context: context,
                      builder: (BuildContext context) {
                        return ShowProductsScreen(
                          clientId: client.id!,
                          clientName: client.name,
                        );
                      },
                    );
                  }),
                  _buildActionBtn(context, Icons.edit_outlined, l10n.update, colorScheme.secondary, () async {
                    isUpdate = true;
                    client.id = client.id;
                    nameController.text = client.name;
                    companyController.text = client.company;
                    client.date = client.date;

                    await showDialog(
                      context: context,
                      builder: (context) {
                        return AddClientForm(client: client);
                      },
                    );
                  }),
                  _buildActionBtn(context, Icons.delete_outline, l10n.delete, colorScheme.error, () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: Text('تأكيد الحذف'),
                        content: Text('هل أنت متأكد من حذف هذا العميل وجميع منتجاته؟ لا يمكن التراجع عن هذا الإجراء.'),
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
                      BlocProvider.of<ClientCubit>(context).deleteClient(id: client.id!);
                    }
                  }),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoChip(BuildContext context, {required IconData icon, required String label, required Color color, required Color backgroundColor}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(color: color, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _buildActionBtn(BuildContext context, IconData icon, String label, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 4),
            Text(label, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: color)),
          ],
        ),
      ),
    );
  }
}
