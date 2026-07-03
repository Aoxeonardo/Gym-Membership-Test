import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/app_store.dart';
import '../../models/member.dart';
import '../../models/membership.dart';
import '../../models/membership_package.dart';
import '../../utils/app_formatters.dart';
import '../../widgets/status_chip.dart';

class MembershipPage extends StatelessWidget {
  const MembershipPage({super.key});

  Future<void> _openMembershipForm(BuildContext context) async {
    await showDialog<bool>(
      context: context,
      builder: (_) => const _MembershipFormDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final memberships = store.memberships;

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
                'Aktivasi dan Perpanjangan',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              FilledButton.icon(
                onPressed: () => _openMembershipForm(context),
                icon: const Icon(Icons.add_card_outlined),
                label: const Text('Aktivasi / Perpanjang'),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (memberships.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text('Belum ada data membership.'),
              ),
            )
          else
            ...memberships.map((membership) {
              final member = store.getMemberById(membership.memberId);
              final package = store.getPackageById(membership.packageId);

              return Card(
                margin: const EdgeInsets.only(bottom: 14),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    children: [
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const CircleAvatar(
                          child: Icon(Icons.card_membership_outlined),
                        ),
                        title: Text(
                          member?.name ?? 'Member',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          '${package?.name ?? '-'} · ${formatCurrency(membership.priceAtPurchase)}',
                        ),
                        trailing: StatusChip(
                          label: store.membershipStatusLabel(membership),
                        ),
                      ),
                      const Divider(),
                      Row(
                        children: [
                          Expanded(
                            child: _MembershipInfo(
                              label: 'Periode',
                              value:
                                  '${formatDate(membership.startDate)} - ${formatDate(membership.endDate)}',
                            ),
                          ),
                          Expanded(
                            child: _MembershipInfo(
                              label: 'Sisa Hari',
                              value: store.membershipStatus(membership) == 'expired'
                                  ? 'Selesai'
                                  : '${store.daysUntil(membership.endDate)} hari',
                            ),
                          ),
                        ],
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

class _MembershipInfo extends StatelessWidget {
  final String label;
  final String value;

  const _MembershipInfo({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        text: '$label\n',
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: Colors.black54,
            ),
        children: [
          TextSpan(
            text: value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.black87,
                ),
          ),
        ],
      ),
    );
  }
}

class _MembershipFormDialog extends StatefulWidget {
  const _MembershipFormDialog();

  @override
  State<_MembershipFormDialog> createState() => _MembershipFormDialogState();
}

class _MembershipFormDialogState extends State<_MembershipFormDialog> {
  String? _selectedMemberId;
  String? _selectedPackageId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final store = context.read<AppStore>();
    _selectedMemberId ??= store.members.isNotEmpty ? store.members.first.id : null;
    _selectedPackageId ??=
        store.activePackages.isNotEmpty ? store.activePackages.first.id : null;
  }

  Future<void> _save() async {
    if (_selectedMemberId == null || _selectedPackageId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih member dan paket terlebih dahulu.')),
      );
      return;
    }

    final result = await context.read<AppStore>().createMembership(
          memberId: _selectedMemberId!,
          packageId: _selectedPackageId!,
        );

    if (!mounted) return;

    if (result != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result)),
      );
      return;
    }

    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final members = store.members.toList()
      ..sort((a, b) => a.name.compareTo(b.name));
    final packages = store.activePackages;
    final selectedMember =
        _selectedMemberId == null ? null : store.getMemberById(_selectedMemberId!);
    final selectedPackage = _selectedPackageId == null
        ? null
        : store.getPackageById(_selectedPackageId!);
    final activeMembership = selectedMember == null
        ? null
        : store.activeMembershipForMember(selectedMember.id);

    DateTime? nextStartDate;
    if (selectedMember != null) {
      final memberships = store.membershipsForMember(selectedMember.id);
      final today = DateTime.now();
      final todayOnly = DateTime(today.year, today.month, today.day);

      if (memberships.isNotEmpty) {
        final latestEnd = memberships
            .map((item) => item.endDate)
            .reduce((a, b) => a.isAfter(b) ? a : b);
        final latestEndOnly =
            DateTime(latestEnd.year, latestEnd.month, latestEnd.day);

        nextStartDate = !latestEndOnly.isBefore(todayOnly)
            ? latestEndOnly.add(const Duration(days: 1))
            : todayOnly;
      } else {
        nextStartDate = todayOnly;
      }
    }

    return AlertDialog(
      title: const Text('Aktivasi / Perpanjang Membership'),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            children: [
              DropdownButtonFormField<String>(
                isExpanded: true,
                value: _selectedMemberId,
                items: members
                    .map(
                      (item) => DropdownMenuItem(
                        value: item.id,
                        child: Text('${item.name} (${item.memberCode})',
                        overflow: TextOverflow.ellipsis,),
                      ),
                    )
                    .toList(),
                decoration: const InputDecoration(labelText: 'Pilih Member'),
                onChanged: (value) {
                  setState(() {
                    _selectedMemberId = value;
                  });
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                isExpanded: true,
                value: _selectedPackageId,
                items: packages
                    .map(
                      (item) => DropdownMenuItem(
                        value: item.id,
                        child: Text(
                          '${item.name} - ${formatCurrency(item.price)}',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                decoration: const InputDecoration(labelText: 'Pilih Paket'),
                onChanged: (value) {
                  setState(() {
                    _selectedPackageId = value;
                  });
                },
              ),
              const SizedBox(height: 16),
              if (selectedMember != null)
                _MembershipPreviewCard(
                  member: selectedMember,
                  package: selectedPackage,
                  activeMembership: activeMembership,
                  nextStartDate: nextStartDate,
                ),
            ],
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

class _MembershipPreviewCard extends StatelessWidget {
  final Member member;
  final MembershipPackage? package;
  final Membership? activeMembership;
  final DateTime? nextStartDate;

  const _MembershipPreviewCard({
    required this.member,
    required this.package,
    required this.activeMembership,
    required this.nextStartDate,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withOpacity(0.06),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Preview Aktivasi',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 8),
          Text('Member: ${member.name}'),
          Text('Paket: ${package?.name ?? '-'}'),
          const SizedBox(height: 8),
          if (activeMembership != null)
            Text(
              'Membership aktif sekarang sampai ${formatDate(activeMembership!.endDate)}.',
            )
          else
            const Text('Member belum memiliki membership aktif.'),
          if (nextStartDate != null)
            Text('Mulai paket baru: ${formatDate(nextStartDate!)}'),
        ],
      ),
    );
  }
}
