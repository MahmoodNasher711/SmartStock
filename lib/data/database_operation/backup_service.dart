import 'dart:convert';
import 'dart:io';
import 'package:csv/csv.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart';
import '../models/clients.dart';
import '../models/product.dart';
import 'database_services.dart';

class BackupRestoreService {
  final LocalServices _dbServices = LocalServices();

  Future<String?> exportJson() async {
    try {
      final clients = await _dbServices.getClients();
      final products = await _dbServices.getAllGlobalProducts();

      final backupData = {
        'appName': 'SmartStock',
        'backupVersion': '1.1',
        'exportDate': DateTime.now().toIso8601String(),
        'clientsCount': clients.length,
        'productsCount': products.length,
        'clients': clients,
        'products': products,
      };

      final String jsonStr = jsonEncode(backupData);
      
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/smartstock_backup_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.json');
      await file.writeAsString(jsonStr);
      
      return file.path;
    } catch (e) {
      print('Error exporting JSON: $e');
      return null;
    }
  }

  Future<String?> exportCsv() async {
    try {
      final products = await _dbServices.getAllGlobalProducts();
      List<List<String>> csvData = [
        ['Product ID', 'Client ID', 'Name', 'Type', 'Quantity', 'Start Date', 'End Date', 'Barcode']
      ];

      for (var p in products) {
        csvData.add([
          p['id'].toString(),
          p['clientId'].toString(),
          p['name'].toString(),
          p['type'].toString(),
          p['quantity'].toString(),
          p['startDate'].toString(),
          p['endDate'].toString(),
          p['barcode']?.toString() ?? '',
        ]);
      }

      String csvStr = const CsvEncoder().convert(csvData);
      
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/smartstock_report_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.csv');
      await file.writeAsString(csvStr);
      
      return file.path;
    } catch (e) {
      print('Error exporting CSV: $e');
      return null;
    }
  }

  Future<bool> shareFile(String filePath) async {
    try {
      final result = await Share.shareXFiles([XFile(filePath)], text: 'SmartStock Backup/Report');
      return result.status == ShareResultStatus.success;
    } catch (e) {
      print('Error sharing file: $e');
      return false;
    }
  }

  Future<Map<String, dynamic>?> pickAndValidateBackup() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );

      if (result != null && result.files.single.path != null) {
        final file = File(result.files.single.path!);
        final String content = await file.readAsString();
        final Map<String, dynamic> data = jsonDecode(content);

        if (data['appName'] != 'SmartStock' || data['clients'] == null || data['products'] == null) {
          throw const FormatException('Invalid backup file');
        }

        return data;
      }
      return null;
    } catch (e) {
      print('Error picking or validating backup: $e');
      throw const FormatException('Invalid or corrupted backup file');
    }
  }

  Future<String?> _createAutoBackup() async {
    try {
      final path = await exportJson();
      if (path != null) {
        final originalFile = File(path);
        final directory = await getApplicationDocumentsDirectory();
        final autoBackupFile = File('${directory.path}/auto_backup_before_restore.json');
        await originalFile.copy(autoBackupFile.path);
        return autoBackupFile.path;
      }
      return null;
    } catch (e) {
      print('Error creating auto backup: $e');
      return null;
    }
  }

  Future<bool> restoreFromJson(Map<String, dynamic> backupData) async {
    try {
      // 1. Create Auto Backup
      await _createAutoBackup();

      // 2. Parse Data
      final List<dynamic> clientsList = backupData['clients'];
      final List<dynamic> productsList = backupData['products'];

      final List<Client> clientsToInsert = clientsList.map((c) => Client.fromJson(c)).toList();
      final List<Product> productsToInsert = productsList.map((p) => Product.fromJson(p)).toList();

      // 3. Restore in a single transaction (Rollback on failure)
      await _dbServices.restoreDataTx(clientsToInsert, productsToInsert);

      return true;
    } catch (e) {
      print('Error during restore: $e');
      return false;
    }
  }
}
