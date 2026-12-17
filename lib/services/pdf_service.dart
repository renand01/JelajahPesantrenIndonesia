import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/pesantren.dart';

class PdfService {
  static const PdfColor _darkTeal = PdfColor.fromInt(0xFF1A6B5A);
  static const PdfColor _headerTeal = PdfColor.fromInt(0xFF1B7B6A);
  static const PdfColor _lightMint = PdfColor.fromInt(0xFFC4E6C3);
  static const PdfColor _softBg = PdfColor.fromInt(0xFFF3FAF6);
  static const PdfColor _borderColor = PdfColor.fromInt(0xFFB2DFDB);

  /// Generate a formatted PDF document for a pesantren's details.
  static Future<Uint8List> generatePesantrenPdf({
    required Pesantren pesantren,
    required String namaKabupaten,
  }) async {
    final doc = pw.Document(
      title: 'Detail Pesantren - ${pesantren.nama}',
      author: 'Jelajah Pesantren Indonesia',
    );

    final now = DateTime.now();
    final formattedDate =
        '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year} '
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
              // Header Banner
              pw.Container(
                padding: const pw.EdgeInsets.all(24),
                decoration: pw.BoxDecoration(
                  color: _headerTeal,
                  borderRadius: pw.BorderRadius.circular(14),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.center,
                  children: [
                    pw.Text(
                      'JELAJAH PESANTREN INDONESIA',
                      style: pw.TextStyle(
                        color: _lightMint,
                        fontSize: 10,
                        fontWeight: pw.FontWeight.bold,
                        letterSpacing: 1.4,
                      ),
                    ),
                    pw.SizedBox(height: 10),
                    pw.Text(
                      pesantren.nama,
                      textAlign: pw.TextAlign.center,
                      style: pw.TextStyle(
                        color: PdfColors.white,
                        fontSize: 22,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 10),
                    pw.Container(
                      padding: const pw.EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 5,
                      ),
                      decoration: pw.BoxDecoration(
                        color: _lightMint,
                        borderRadius: pw.BorderRadius.circular(16),
                      ),
                      child: pw.Text(
                        'NSPP: ${pesantren.nspp.isNotEmpty ? pesantren.nspp : '-'}',
                        style: pw.TextStyle(
                          color: _darkTeal,
                          fontSize: 12,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              pw.SizedBox(height: 24),

              pw.Text(
                'Informasi Detail Pesantren',
                style: pw.TextStyle(
                  color: _darkTeal,
                  fontSize: 15,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 12),

              _buildPdfInfoRow('Nama Pesantren', pesantren.nama),
              _buildPdfInfoRow('NSPP', pesantren.nspp.isNotEmpty ? pesantren.nspp : '-'),
              _buildPdfInfoRow(
                'Pengasuh / Kyai',
                pesantren.kyai.isNotEmpty ? pesantren.kyai : '-',
              ),
              _buildPdfInfoRow(
                'Alamat',
                pesantren.alamat.isNotEmpty ? pesantren.alamat : '-',
              ),
              _buildPdfInfoRow('Kabupaten / Kota', namaKabupaten),
              _buildPdfInfoRow('ID Pesantren', pesantren.id),

              pw.Spacer(),

              pw.Divider(color: _borderColor),
              pw.SizedBox(height: 8),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'Diunduh dari Aplikasi Jelajah Pesantren Indonesia',
                    style: const pw.TextStyle(
                      color: PdfColors.grey600,
                      fontSize: 9,
                    ),
                  ),
                  pw.Text(
                    'Tanggal: $formattedDate',
                    style: const pw.TextStyle(
                      color: PdfColors.grey600,
                      fontSize: 9,
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );

    return doc.save();
  }

  static pw.Widget _buildPdfInfoRow(String label, String value) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 10),
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        color: _softBg,
        borderRadius: pw.BorderRadius.circular(10),
        border: pw.Border.all(color: _borderColor, width: 1),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            label,
            style: pw.TextStyle(
              color: PdfColors.grey700,
              fontSize: 10,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            value,
            style: pw.TextStyle(
              color: _darkTeal,
              fontSize: 13,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  /// Build safe filename from pesantren name
  static String buildFileName(Pesantren pesantren) {
    final cleaned = pesantren.nama
        .replaceAll(RegExp(r'[^\w\s-]'), '')
        .trim()
        .replaceAll(RegExp(r'\s+'), '_');
    final base = cleaned.isEmpty ? pesantren.id : cleaned;
    return 'Detail_$base.pdf';
  }

  /// Preview and save/download PDF via native PDF save/print dialog.
  /// Returns true if the PDF was saved/printed, false if cancelled.
  static Future<bool> downloadPesantrenPdf({
    required Pesantren pesantren,
    required String namaKabupaten,
  }) async {
    final bytes = await generatePesantrenPdf(
      pesantren: pesantren,
      namaKabupaten: namaKabupaten,
    );
    final fileName = buildFileName(pesantren);

    return Printing.layoutPdf(
      name: fileName,
      onLayout: (_) async => bytes,
    );
  }

  /// Share PDF file directly
  static Future<void> sharePesantrenPdf({
    required Pesantren pesantren,
    required String namaKabupaten,
  }) async {
    final bytes = await generatePesantrenPdf(
      pesantren: pesantren,
      namaKabupaten: namaKabupaten,
    );
    final fileName = buildFileName(pesantren);

    await Printing.sharePdf(
      bytes: bytes,
      filename: fileName,
    );
  }
}
