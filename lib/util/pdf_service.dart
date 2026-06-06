import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:http/http.dart' as http;
import '../data/models/product.dart';
import 'package:logger/logger.dart';

final _logger = Logger();

class PDFService {
  static Future<Uint8List> _loadImage(String? imagePath) async {
    if (imagePath != null && imagePath.isNotEmpty) {
      if (imagePath.startsWith('http')) {
        try {
          final response = await http.get(Uri.parse(imagePath));
          if (response.statusCode == 200) {
            return response.bodyBytes;
          }
        } catch (e) {
          _logger.e('Failed to load image: $e');
        }
      } else {
        final file = File(imagePath);
        if (await file.exists()) {
          return await file.readAsBytes();
        }
      }
    }
    // Return a default image if the original is null/empty
    return (await rootBundle.load('assets/images/default_product.jpg')).buffer.asUint8List();
  }

  static Future<void> generateAndSharePDF({
    required String clientName,
    required List<Product> products,
  }) async {
    final pdf = pw.Document();
    final font = pw.Font.ttf(await rootBundle.load("fonts/Bahij TheSansArabic Bold.ttf"));

    // Preload images asynchronously
    List<List<dynamic>> tableData = [];
    for (var product in products) {
      final imageBytes = await _loadImage(product.image);
      tableData.add([
        pw.Container(
          width: 40,
          height: 40,
          child: pw.Image(pw.MemoryImage(imageBytes), fit: pw.BoxFit.cover),
        ),
        product.name,
        product.type,
        product.quantity.toString(),
        product.startDate,
        product.endDate,
      ]);
    }

    pdf.addPage(
      pw.Page(
        theme: pw.ThemeData.withFont(base: font),
        textDirection: pw.TextDirection.rtl,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'قائمة منتجات العميل: $clientName',
                style: pw.TextStyle(font: font, fontSize: 22, fontWeight: pw.FontWeight.bold),
              ),
              pw.SizedBox(height: 10),
              pw.TableHelper.fromTextArray(
                headers: ['الصورة', 'اسم المنتج', 'النوع', 'الكمية', 'تاريخ البدء', 'تاريخ الانتهاء'],
                data: tableData,
                headerStyle: pw.TextStyle(font: font, fontSize: 14, fontWeight: pw.FontWeight.bold),
                cellStyle: pw.TextStyle(font: font, fontSize: 12),
              ),
            ],
          );
        },
      ),
    );

    final output = await getTemporaryDirectory();
    final file = File('${output.path}/client_products.pdf');
    await file.writeAsBytes(await pdf.save());

    await Share.shareXFiles([XFile(file.path)], text: 'قائمة منتجات العميل');
  }
}
