import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/app_store.dart';
import '../../utils/app_formatters.dart';

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final notifications = store.notifications;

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
                'Monitoring Masa Aktif',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              OutlinedButton.icon(
                onPressed: notifications.isEmpty
                    ? null
                    : () => context.read<AppStore>().markAllNotificationsAsRead(),
                icon: const Icon(Icons.done_all),
                label: const Text('Tandai Semua Dibaca'),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (notifications.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text('Tidak ada notifikasi membership yang mendekati habis.'),
              ),
            )
          else
            ...notifications.map((item) {
              final member = store.getMemberById(item.memberId);

              return Card(
                margin: const EdgeInsets.only(bottom: 14),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    children: [
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(
                          backgroundColor: item.isRead
                              ? Colors.grey.shade200
                              : Theme.of(context)
                                  .colorScheme
                                  .primary
                                  .withOpacity(0.1),
                          child: Icon(
                            item.isRead
                                ? Icons.mark_email_read_outlined
                                : Icons.notification_important_outlined,
                          ),
                        ),
                        title: Text(
                          item.title,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          '${member?.name ?? 'Member'} · ${formatDateTime(item.createdAt)}',
                        ),
                        trailing: item.isRead
                            ? const Chip(label: Text('Dibaca'))
                            : const Chip(label: Text('Baru')),
                      ),
                      const Divider(),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(item.message),
                      ),
                      if (!item.isRead) ...[
                        const SizedBox(height: 12),
                        Align(
                          alignment: Alignment.centerRight,
                          child: FilledButton.icon(
                            onPressed: () {
                              context
                                  .read<AppStore>()
                                  .markNotificationAsRead(item.id);
                            },
                            icon: const Icon(Icons.done),
                            label: const Text('Tandai Dibaca'),
                          ),
                        ),
                      ],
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
