import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/app_store.dart';
import '../../models/membership_package.dart';
import '../../utils/app_formatters.dart';
import 'transaction_success_page.dart';

/// Halaman pembayaran: ringkasan + pilih metode (simulasi) -> bayar.
class PaymentPage extends StatefulWidget {
  final MembershipPackage package;
  final int quantity;

  const PaymentPage({
    super.key,
    required this.package,
    required this.quantity,
  });

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  static const _methods = ['Tunai', 'Transfer Bank', 'E-Wallet'];
  String _method = _methods.first;
  bool _processing = false;

  double get _total => widget.package.price * widget.quantity;

  Future<void> _pay() async {
    setState(() => _processing = true);

    final result = await context.read<AppStore>().createTransaction(
          packageId: widget.package.id,
          quantity: widget.quantity,
          paymentMethod: _method,
        );

    if (!mounted) return;
    setState(() => _processing = false);

    if (result.error != null || result.transaction == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.error ?? 'Transaksi gagal.')),
      );
      return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) =>
            TransactionSuccessPage(transaction: result.transaction!),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pembayaran')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Ringkasan Pesanan',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      _row('Paket', widget.package.name),
                      _row('Durasi/paket', '${widget.package.durationDays} hari'),
                      _row('Harga Satuan', formatCurrency(widget.package.price)),
                      _row('Quantity', '${widget.quantity}'),
                      _row(
                        'Total Durasi',
                        '${widget.package.durationDays * widget.quantity} hari',
                      ),
                      const Divider(height: 24),
                      _row('Total Bayar', formatCurrency(_total), bold: true),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Metode Pembayaran',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              ..._methods.map(
                (m) => RadioListTile<String>(
                  value: m,
                  groupValue: _method,
                  title: Text(m),
                  contentPadding: EdgeInsets.zero,
                  onChanged: _processing
                      ? null
                      : (value) => setState(() => _method = value!),
                ),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _processing ? null : _pay,
                icon: _processing
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.payment),
                label: Text(_processing ? 'Memproses...' : 'Bayar Sekarang'),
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
        children: [
          Expanded(
            child: Text(label, style: const TextStyle(color: Colors.black54)),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
              fontSize: bold ? 16 : 14,
            ),
          ),
        ],
      ),
    );
  }
}
