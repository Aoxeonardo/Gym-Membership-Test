import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/app_store.dart';
import '../../utils/app_formatters.dart';
import 'payment_page.dart';
import 'transaction_success_page.dart';

/// Halaman member memilih paket + quantity sebelum lanjut ke pembayaran.
class PurchasePage extends StatefulWidget {
  const PurchasePage({super.key});

  @override
  State<PurchasePage> createState() => _PurchasePageState();
}

class _PurchasePageState extends State<PurchasePage> {
  String? _selectedPackageId;
  int _quantity = 1;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final member = store.currentMember;
    final packages = store.activePackages;

    if (member == null) {
      return const Center(child: Text('Member tidak ditemukan.'));
    }

    // Default pilih paket pertama.
    _selectedPackageId ??= packages.isNotEmpty ? packages.first.id : null;
    final selected = _selectedPackageId == null
        ? null
        : store.getPackageById(_selectedPackageId!);
    final total = selected == null ? 0.0 : selected.price * _quantity;
    final history = store.transactionsForMember(member.id);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Beli Paket Membership',
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),

          if (packages.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text('Belum ada paket tersedia.'),
              ),
            )
          else
            ...packages.map((pkg) {
              final isSelected = pkg.id == _selectedPackageId;
              return Card(
                color: isSelected
                    ? Theme.of(context).colorScheme.primaryContainer
                    : null,
                child: RadioListTile<String>(
                  value: pkg.id,
                  groupValue: _selectedPackageId,
                  onChanged: (value) => setState(() {
                    _selectedPackageId = value;
                  }),
                  title: Text(
                    pkg.name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    '${pkg.durationDays} hari · ${formatCurrency(pkg.price)}'
                    '${pkg.description.isNotEmpty ? '\n${pkg.description}' : ''}',
                  ),
                  isThreeLine: pkg.description.isNotEmpty,
                ),
              );
            }),

          const SizedBox(height: 12),

          // Quantity stepper
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Quantity',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  Row(
                    children: [
                      IconButton(
                        onPressed: _quantity > 1
                            ? () => setState(() => _quantity--)
                            : null,
                        icon: const Icon(Icons.remove_circle_outline),
                      ),
                      Text('$_quantity',
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold)),
                      IconButton(
                        onPressed: _quantity < 99
                            ? () => setState(() => _quantity++)
                            : null,
                        icon: const Icon(Icons.add_circle_outline),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),

          // Total + lanjut
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total', style: TextStyle(fontSize: 16)),
                      Text(
                        formatCurrency(total),
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: selected == null
                          ? null
                          : () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => PaymentPage(
                                    package: selected,
                                    quantity: _quantity,
                                  ),
                                ),
                              );
                            },
                      icon: const Icon(Icons.arrow_forward),
                      label: const Text('Lanjut Pembayaran'),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),
          Text(
            'Riwayat Transaksi',
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          if (history.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text('Belum ada transaksi.'),
            )
          else
            ...history.map((trx) {
              return Card(
                child: ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.receipt_long)),
                  title: Text(trx.invoiceNo),
                  subtitle: Text(
                    '${trx.packageName} ×${trx.quantity}\n'
                    '${formatDateTime(trx.createdAt)}',
                  ),
                  isThreeLine: true,
                  trailing: Text(
                    formatCurrency(trx.totalAmount),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => TransactionSuccessPage(
                          transaction: trx,
                          popOnly: true,
                        ),
                      ),
                    );
                  },
                ),
              );
            }),
        ],
      ),
    );
  }
}
