import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../data/app_store.dart';
import '../../utils/app_formatters.dart';
import '../../widgets/status_chip.dart';

class MyQrPage extends StatelessWidget {
  const MyQrPage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final member = store.currentMember;

    if (member == null) {
      return const Center(child: Text('Member tidak ditemukan.'));
    }

    final membership = store.activeMembershipForMember(member.id);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Text(
                'QR Member',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              Text(member.name),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                color: Colors.white,
                child: QrImageView(
                  data: member.memberCode,
                  size: 240,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                member.memberCode,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 16),
              StatusChip(
                label: membership != null ? 'Aktif' : 'Nonaktif',
              ),
              const SizedBox(height: 12),
              Text(
                membership != null
                    ? 'Masa aktif sampai ${formatDate(membership.endDate)}'
                    : 'Belum ada membership aktif',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
