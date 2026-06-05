import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/app_store.dart';
import '../../utils/app_formatters.dart';
import '../../widgets/status_chip.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final member = store.currentMember;

    if (member == null) {
      return const Center(child: Text('Member tidak ditemukan.'));
    }

    final records = store.checkInsForMember(member.id);

    if (records.isEmpty) {
      return const Center(child: Text('Belum ada riwayat check-in.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: records.length,
      itemBuilder: (context, index) {
        final record = records[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 14),
          child: ListTile(
            leading: const CircleAvatar(
              child: Icon(Icons.fitness_center),
            ),
            title: Text(record.note),
            subtitle: Text(
              '${formatDateTime(record.checkInTime)} · ${record.method}',
            ),
            trailing: const StatusChip(label: 'Berhasil'),
          ),
        );
      },
    );
  }
}
