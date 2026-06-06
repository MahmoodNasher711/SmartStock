import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/cubit/product_cubit.dart';
import '../../data/models/clients.dart';
import '../../l10n/app_localizations.dart';

class ExpiringClientsScreen extends StatelessWidget {
  const ExpiringClientsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.notifications),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              BlocProvider.of<ProductCubit>(context).checkAndNotifyExpiringProducts();
            },
          ),
        ],
      ),
      body: BlocBuilder<ProductCubit, ProductState>(
        builder: (context, state) {
          if (state is CheckExpiringInitial) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is CheckExpiringFailed) {
            return Center(
              child: Text(
                l10n.noClientsYet,
                style: TextStyle(fontSize: 18, color: Theme.of(context).colorScheme.error),
              ),
            );
          } else if (state is CheckExpiringSuccess) {
            final groupedClients = state.clients;

            if (groupedClients.values.every((group) => group.isEmpty)) {
              return Center(
                child: Text(
                  l10n.noClientsYet,
                  style: TextStyle(fontSize: 18, color: Theme.of(context).colorScheme.onSurfaceVariant),
                ),
              );
            }

            return ListView(
              padding: const EdgeInsets.all(8.0),
              children: groupedClients.entries
                  .where((entry) => entry.value.isNotEmpty)
                  .map((entry) => _buildSection(context, entry.key, entry.value))
                  .toList(),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildSection(BuildContext context, String category, List<Client> clients) {
    final colorScheme = Theme.of(context).colorScheme;
    final Map<String, Color> categoryColors = {
      'expired': colorScheme.error,
      'today': colorScheme.errorContainer,
      'nextDay': colorScheme.tertiary,
      'twoDays': colorScheme.tertiaryContainer,
    };

    return ExpansionTile(
      title: Text(
        _capitalize(category),
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: categoryColors[category],
        ),
      ),
      children: clients.map((client) => _buildClientTile(context, client, categoryColors[category]!)).toList(),
    );
  }

  Widget _buildClientTile(BuildContext context, Client client, Color tileColor) {
    return Card(
      color: tileColor,
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      child: ListTile(
        title: Text(client.name, style: const TextStyle(fontSize: 16)),
        subtitle: Text(client.company),
        trailing: Icon(Icons.warning, color: Theme.of(context).colorScheme.onSurface),
      ),
    );
  }

  String _capitalize(String text) => text[0].toUpperCase() + text.substring(1);
}
