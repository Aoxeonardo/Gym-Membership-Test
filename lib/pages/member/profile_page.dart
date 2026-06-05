import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/app_store.dart';
import '../../utils/app_formatters.dart';

class MemberProfilePage extends StatelessWidget {
  const MemberProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final member = store.currentMember;

    if (member == null) {
      return const Center(child: Text('Member tidak ditemukan.'));
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const CircleAvatar(
                    radius: 40,
                    child: Icon(Icons.person_outline, size: 36),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    member.name,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(member.email),
                  const SizedBox(height: 20),
                  ListTile(
                    leading: const Icon(Icons.qr_code_outlined),
                    title: const Text('Kode Member'),
                    subtitle: Text(member.memberCode),
                  ),
                  ListTile(
                    leading: const Icon(Icons.phone_outlined),
                    title: const Text('Nomor HP'),
                    subtitle: Text(member.phone),
                  ),
                  ListTile(
                    leading: const Icon(Icons.cake_outlined),
                    title: const Text('Tanggal Lahir'),
                    subtitle: Text(formatDate(member.birthDate)),
                  ),
                  ListTile(
                    leading: const Icon(Icons.home_outlined),
                    title: const Text('Alamat'),
                    subtitle: Text(member.address),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () => context.read<AppStore>().logout(),
            icon: const Icon(Icons.logout),
            label: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}