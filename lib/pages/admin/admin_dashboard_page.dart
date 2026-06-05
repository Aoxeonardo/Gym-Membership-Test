import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/app_store.dart';
import '../../utils/app_formatters.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/status_chip.dart';

class AdminDashboardPage extends StatelessWidget {
  const AdminDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final recentCheckins = store.checkins.take(5).toList();
    final expiringMemberships = store.memberships.where((item) {
      final remaining = store.daysUntil(item.endDate);
      return store.membershipStatus(item) == 'active' &&
          remaining >= 0 &&
          remaining <= 7;
    }).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Ringkasan Gym Hari Ini',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Pantau member aktif, check-in, dan masa aktif membership dari satu layar.',
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              StatCard(
                icon: Icons.people_alt_outlined,
                title: 'Member Aktif',
                value: '${store.activeMembersCount}',
                subtitle: 'Member dengan membership aktif',
              ),
              StatCard(
                icon: Icons.person_add_alt_1_outlined,
                title: 'Member Baru',
                value: '${store.newMembersThisMonth}',
                subtitle: 'Bergabung bulan ini',
              ),
              StatCard(
                icon: Icons.warning_amber_outlined,
                title: 'Segera Habis',
                value: '${store.expiringSoonCount}',
                subtitle: 'Perlu ditindaklanjuti admin',
              ),
              StatCard(
                icon: Icons.login_outlined,
                title: 'Check-in Hari Ini',
                value: '${store.todayCheckInsCount}',
                subtitle: 'Kehadiran tercatat hari ini',
              ),
            ],
          ),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Membership Akan Habis',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 12),
                  if (expiringMemberships.isEmpty)
                    const Text('Tidak ada membership yang akan habis dalam 7 hari.')
                  else
                    ...expiringMemberships.map((membership) {
                      final member = store.getMemberById(membership.memberId);
                      if (member == null) {
                        return const SizedBox.shrink();
                      }

                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const CircleAvatar(
                          child: Icon(Icons.person_outline),
                        ),
                        title: Text(member.name),
                        subtitle: Text(
                          'Berakhir ${formatDate(membership.endDate)} · sisa ${store.daysUntil(membership.endDate)} hari',
                        ),
                        trailing: const StatusChip(label: 'Aktif'),
                      );
                    }),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Aktivitas Check-in Terbaru',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 12),
                  if (recentCheckins.isEmpty)
                    const Text('Belum ada check-in.')
                  else
                    ...recentCheckins.map((record) {
                      final member = store.getMemberById(record.memberId);
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const CircleAvatar(
                          child: Icon(Icons.qr_code_scanner),
                        ),
                        title: Text(member?.name ?? 'Member'),
                        subtitle: Text(
                          '${record.note} · ${formatDateTime(record.checkInTime)}',
                        ),
                        trailing: const StatusChip(label: 'Berhasil'),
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
