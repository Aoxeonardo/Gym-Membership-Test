import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/transaction_record.dart';
import 'app_formatters.dart';

Future<Uint8List> buildInvoicePdf(TransactionRecord t) async {
  final doc = pw.Document();

  pw.Widget row(String label, String value, {bool bold = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 3),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label, style: const pw.TextStyle(fontSize: 11)),
          pw.Text(
            value,
            style: pw.TextStyle(
              fontSize: 11,
              fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  doc.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.a5,
      build: (context) {
        return pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            // Header
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text("Gyro's Fit",
                        style: pw.TextStyle(
                            fontSize: 20, fontWeight: pw.FontWeight.bold)),
                    pw.Text('Gym Membership',
                        style: const pw.TextStyle(
                            fontSize: 10, color: PdfColors.grey700)),
                  ],
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text('NOTA TRANSAKSI',
                        style: pw.TextStyle(
                            fontSize: 12, fontWeight: pw.FontWeight.bold)),
                    pw.Text(t.invoiceNo,
                        style: const pw.TextStyle(fontSize: 11)),
                  ],
                ),
              ],
            ),
            pw.SizedBox(height: 12),
            pw.Divider(),
            pw.SizedBox(height: 8),

            // Info member & waktu
            row('Waktu Transaksi', formatDateTime(t.createdAt)),
            row('Nama Member', t.memberName),
            row('ID / Kode Member', t.memberCode),
            pw.SizedBox(height: 8),
            pw.Divider(),
            pw.SizedBox(height: 8),

            // Rincian paket
            row('Paket', t.packageName),
            row('Harga Satuan', formatCurrency(t.unitPrice)),
            row('Quantity', '${t.quantity}'),
            row('Metode Pembayaran', t.paymentMethod),
            pw.SizedBox(height: 8),
            pw.Divider(),
            pw.SizedBox(height: 8),

            // Total & status
            row('TOTAL', formatCurrency(t.totalAmount), bold: true),
            row('Status', t.status.toUpperCase() == 'PAID' ? 'LUNAS' : t.status,
                bold: true),

            pw.Spacer(),
            pw.Center(
              child: pw.Text(
                'Terima kasih telah berlangganan di Gyro\'s Fit.',
                style: const pw.TextStyle(
                    fontSize: 10, color: PdfColors.grey700),
              ),
            ),
          ],
        );
      },
    ),
  );

  return doc.save();
}
