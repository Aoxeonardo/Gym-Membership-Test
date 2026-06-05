import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/app_store.dart';
import '../../utils/app_formatters.dart';
import '../../widgets/status_chip.dart';

class MemberHomePage extends StatelessWidget {
  const MemberHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final member = store.currentMember;

    if (member == null) {
      return const Center(child: Text('Member tidak ditemukan.'));
    }

    final activeMembership = store.activeMembershipForMember(member.id);
    final nextMembership = store.nextScheduledMembershipForMember(member.id);
    final checkins = store.checkInsForMember(member.id).take(5).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Halo, ${member.name}',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          Text('Kode member: ${member.memberCode}'),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Status Membership',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 12),
                  if (activeMembership != null) ...[
                    const StatusChip(label: 'Aktif'),
                    const SizedBox(height: 12),
                    Text('Berlaku sampai ${formatDate(activeMembership.endDate)}'),
                    Text('Sisa ${store.daysUntil(activeMembership.endDate)} hari'),
                  ] else ...[
                    const StatusChip(label: 'Nonaktif'),
                    const SizedBox(height: 12),
                    const Text('Saat ini belum ada membership aktif.'),
                  ],
                  if (nextMembership != null) ...[
                    const SizedBox(height: 16),
                    Text(
                      'Perpanjangan berikutnya mulai ${formatDate(nextMembership.startDate)} sampai ${formatDate(nextMembership.endDate)}',
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Riwayat Check-in Terakhir',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 12),
                  if (checkins.isEmpty)
                    const Text('Belum ada check-in.')
                  else
                    ...checkins.map((record) {
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const CircleAvatar(
                          child: Icon(Icons.login),
                        ),
                        title: Text(record.note),
                        subtitle: Text(formatDateTime(record.checkInTime)),
                      );
                    }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
