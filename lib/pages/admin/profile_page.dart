import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/app_store.dart';

class AdminProfilePage extends StatelessWidget {
  const AdminProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();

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
                    radius: 36,
                    child: Icon(Icons.admin_panel_settings_outlined, size: 32),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    AppStore.adminName,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 4),
                  const Text(AppStore.adminEmail),
                  const SizedBox(height: 20),
                  ListTile(
                    leading: const Icon(Icons.lock_outline),
                    title: const Text('Password Demo'),
                    subtitle: const Text(AppStore.adminPassword),
                  ),
                  ListTile(
                    leading: const Icon(Icons.notifications_outlined),
                    title: const Text('Notifikasi Belum Dibaca'),
                    subtitle: Text('${store.unreadNotificationCount} notifikasi'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Ringkasan Sistem',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 12),
                  Text('Total member: ${store.members.length}'),
                  Text('Total paket: ${store.packages.length}'),
                  Text('Total membership: ${store.memberships.length}'),
                  Text('Total check-in: ${store.checkins.length}'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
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
