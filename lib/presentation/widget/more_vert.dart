import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartstock/presentation/screens/add_client_form.dart';
import '../../constant/string.dart';
import '../../data/models/clients.dart';
import '../../domain/cubit/client_cubit.dart';
import '../../l10n/app_localizations.dart';

class MoreOptionsMenu extends StatelessWidget {
  final Client client; // Accept the Client object to update or delete

  const MoreOptionsMenu({
    super.key,
    required this.client,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      onSelected: (String value) async {
        if (value == 'Update') {
          isUpdate = true;
          client.id = client.id;
          nameController.text = client.name;
          companyController.text = client.company;
          client.date = client.date;

          // Open a dialog to update client information
          await showDialog(
            context: context,
            builder: (context) {
              return AddClientForm(client: client);
            },
          );
        } else if (value == 'Delete') {
          // Show confirmation dialog
          final confirm = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: Text('تأكيد الحذف'), // Fallback text in case l10n is missing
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

          if (confirm == true) {
            if (context.mounted) {
              BlocProvider.of<ClientCubit>(context).deleteClient(id: client.id!);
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