import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/app_store.dart';
import '../../models/membership_package.dart';
import '../../utils/app_formatters.dart';
import '../../widgets/status_chip.dart';

class PackagesPage extends StatelessWidget {
  const PackagesPage({super.key});

  Future<void> _openPackageForm(
    BuildContext context, [
    MembershipPackage? package,
  ]) async {
    await showDialog<bool>(
      context: context,
      builder: (_) => _PackageFormDialog(package: package),
    );
  }

  Future<void> _deletePackage(
    BuildContext context,
    MembershipPackage package,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus Paket'),
        content: Text('Yakin ingin menghapus paket ${package.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) {
      return;
    }

    final message = await context.read<AppStore>().deletePackage(package.id);
    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message ?? 'Paket berhasil dihapus.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final packages = store.packages.toList()
      ..sort((a, b) => a.durationDays.compareTo(b.durationDays));

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            runSpacing: 12,
            spacing: 12,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Kelola Paket Membership',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              FilledButton.icon(
                onPressed: () => _openPackageForm(context),
                icon: const Icon(Icons.add_box_outlined),
                label: const Text('Tambah Paket'),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (packages.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text('Belum ada paket membership.'),
              ),
            )
          else
            ...packages.map((package) {
              return Card(
                margin: const EdgeInsets.only(bottom: 14),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    children: [
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const CircleAvatar(
                          child: Icon(Icons.inventory_2_outlined),
                        ),
                        title: Text(
                          package.name,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          '${package.durationDays} hari · ${formatCurrency(package.price)}',
                        ),
                        trailing: PopupMenuButton<String>(
                          onSelected: (value) {
                            if (value == 'edit') {
                              _openPackageForm(context, package);
                            } else if (value == 'delete') {
                              _deletePackage(context, package);
                            }
                          },
                          itemBuilder: (_) => const [
                            PopupMenuItem(
                              value: 'edit',
                              child: Text('Edit'),
                            ),
                            PopupMenuItem(
                              value: 'delete',
                              child: Text('Hapus'),
                            ),
                          ],
                        ),
                      ),
                      const Divider(),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(package.description),
                      ),
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerRight,
                        child: StatusChip(
                          label: package.isActive ? 'Aktif' : 'Nonaktif',
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _PackageFormDialog extends StatefulWidget {
  final MembershipPackage? package;

  const _PackageFormDialog({this.package});

  @override
  State<_PackageFormDialog> createState() => _PackageFormDialogState();
}

class _PackageFormDialogState extends State<_PackageFormDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _durationController;
  late final TextEditingController _priceController;
  late final TextEditingController _descriptionController;
  late bool _isActive;

  @override
  void initState() {
    super.initState();
    final item = widget.package;
    _nameController = TextEditingController(text: item?.name ?? '');
    _durationController = TextEditingController(
      text: item == null ? '' : item.durationDays.toString(),
    );
    _priceController = TextEditingController(
      text: item == null ? '' : item.price.toStringAsFixed(0),
    );
    _descriptionController = TextEditingController(
      text: item?.description ?? '',
    );
    _isActive = item?.isActive ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _durationController.dispose();
    _priceController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final store = context.read<AppStore>();

    if (widget.package == null) {
      await store.addPackage(
        name: _nameController.text,
        durationDays: int.parse(_durationController.text),
        price: double.parse(_priceController.text),
        description: _descriptionController.text,
        isActive: _isActive,
      );
    } else {
      await store.updatePackage(
        widget.package!.copyWith(
          name: _nameController.text.trim(),
          durationDays: int.parse(_durationController.text),
          price: double.parse(_priceController.text),
          description: _descriptionController.text.trim(),
          isActive: _isActive,
        ),
      );
    }

    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.package != null;

    return AlertDialog(
      title: Text(isEdit ? 'Edit Paket' : 'Tambah Paket'),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'Nama Paket'),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Nama paket wajib diisi.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _durationController,
                  decoration: const InputDecoration(labelText: 'Durasi (hari)'),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    final parsed = int.tryParse(value ?? '');
                    if (parsed == null || parsed <= 0) {
                      return 'Durasi harus berupa angka lebih dari 0.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _priceController,
                  decoration: const InputDecoration(labelText: 'Harga'),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  validator: (value) {
                    final parsed = double.tryParse(value ?? '');
                    if (parsed == null || parsed <= 0) {
                      return 'Harga harus lebih dari 0.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _descriptionController,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Deskripsi'),
                ),
                const SizedBox(height: 12),
                SwitchListTile.adaptive(
                  value: _isActive,
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Paket Aktif'),
                  onChanged: (value) {
                    setState(() {
                      _isActive = value;
                    });
                  },
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: _save,
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}
