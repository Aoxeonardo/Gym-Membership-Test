import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

import '../../models/transaction_record.dart';
import '../../utils/app_formatters.dart';
import '../../utils/invoice_pdf.dart';

/// Halaman report "Transaksi Berhasil" + tombol download PDF.
///
/// [popOnly] = true dipakai saat dibuka dari Riwayat Transaksi (cukup pop saat
/// "Tutup"); saat dari alur pembayaran (false), tombol "Selesai" kembali ke shell.
class TransactionSuccessPage extends StatelessWidget {
  final TransactionRecord transaction;
  final bool popOnly;

  const TransactionSuccessPage({
    super.key,
    required this.transaction,
    this.popOnly = false,
  });

  Future<void> _downloadPdf(BuildContext context) async {
    try {
      final bytes = await buildInvoicePdf(transaction);
      await Printing.sharePdf(
        bytes: bytes,
        filename: 'Invoice-${transaction.invoiceNo}.pdf',
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal membuat PDF: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = transaction;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Transaksi Berhasil'),
        automaticallyImplyLeading: popOnly,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 8),
              const Icon(Icons.check_circle, color: Colors.green, size: 72),
              const SizedBox(height: 8),
              Text(
                'Pembayaran Berhasil',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                formatCurrency(t.totalAmount),
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(height: 20),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      _row('No. Nota', t.invoiceNo),
                      _row('Waktu Transaksi', formatDateTime(t.createdAt)),
                      _row('Nama Member', t.memberName),
                      _row('ID / Kode Member', t.memberCode),
                      const Divider(height: 24),
                      _row('Paket', t.packageName),
                      _row('Harga Satuan', formatCurrency(t.unitPrice)),
                      _row('Quantity', '${t.quantity}'),
                      _row('Metode Pembayaran', t.paymentMethod),
                      const Divider(height: 24),
                      _row('Nominal Total', formatCurrency(t.totalAmount),
                          bold: true),
                      _row(
                        'Status',
                        t.status.toUpperCase() == 'PAID'
                            ? 'LUNAS'
                            : t.status,
                        bold: true,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: () => _downloadPdf(context),
                icon: const Icon(Icons.picture_as_pdf),
                label: const Text('Download PDF'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () {
                  if (popOnly) {
                    Navigator.pop(context);
                  } else {
                    // Kembali ke shell member (buang halaman bayar & beli).
                    Navigator.popUntil(context, (route) => route.isFirst);
                  }
                },
                child: Text(popOnly ? 'Tutup' : 'Selesai'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(String label, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: Text(label, style: const TextStyle(color: Colors.black54)),
          ),
          Expanded(
            flex: 6,
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontWeight: bold ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
