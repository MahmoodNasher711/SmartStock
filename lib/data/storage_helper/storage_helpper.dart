import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/clients.dart';

class StorageHelper {
  // Store categorized expiring clients in SharedPreferences
  static Future<void> storeExpiringClients(Map<String, List<Client>> clients) async {
    final prefs = await SharedPreferences.getInstance();

    final jsonData = jsonEncode({
      'expired': clients['expired']?.map((c) => c.toJson()).toList() ?? [],
      'today': clients['today']?.map((c) => c.toJson()).toList() ?? [],
      'nextDay': clients['nextDay']?.map((c) => c.toJson()).toList() ?? [],
      'twoDays': clients['twoDays']?.map((c) => c.toJson()).toList() ?? [],
    });

    await prefs.setString('expiring_clients', jsonData);
  }

  // Retrieve cached expiring clients from SharedPreferences
  static Future<Map<String, List<Client>>> getStoredExpiringClients() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonData = prefs.getString('expiring_clients');

    if (jsonData != null) {
      final data = jsonDecode(jsonData) as Map<String, dynamic>;
      return {
        'expired': (data['expired'] as List).map((e) => Client.fromJson(e)).toList(),
        'today': (data['today'] as List).map((e) => Client.fromJson(e)).toList(),
        'nextDay': (data['nextDay'] as List).map((e) => Client.fromJson(e)).toList(),
        'twoDays': (data['twoDays'] as List).map((e) => Client.fromJson(e)).toList(),
      };
    }

    return {'expired': [], 'today': [], 'nextDay': [], 'twoDays': []};
  }
}
