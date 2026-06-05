import 'package:flutter/material.dart';

class StatusChip extends StatelessWidget {
  final String label;

  const StatusChip({
    super.key,
    required this.label,
  });

  Color _colorForLabel() {
    switch (label.toLowerCase()) {
      case 'aktif':
      case 'berhasil':
      case 'aktif sekarang':
        return Colors.green;
      case 'terjadwal':
      case 'menunggu':
        return Colors.orange;
      case 'kedaluwarsa':
      case 'expired':
      case 'nonaktif':
      case 'gagal':
        return Colors.red;
      default:
        return Colors.indigo;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _colorForLabel();

    return Chip(
      label: Text(label),
      backgroundColor: color.withOpacity(0.12),
      labelStyle: TextStyle(
        color: color,
        fontWeight: FontWeight.w600,
      ),
      side: BorderSide(
        color: color.withOpacity(0.18),
      ),
      visualDensity: VisualDensity.compact,
    );
  }
}
