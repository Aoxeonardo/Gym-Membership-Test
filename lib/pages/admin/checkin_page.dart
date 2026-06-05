import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/app_store.dart';
import '../../models/member.dart';
import '../../models/membership.dart';
import '../../utils/app_formatters.dart';
import '../../widgets/status_chip.dart';

class CheckInPage extends StatefulWidget {
  const CheckInPage({super.key});

  @override
  State<CheckInPage> createState() => _CheckInPageState();
}

class _CheckInPageState extends State<CheckInPage> {
  final _codeController = TextEditingController();

  Member? _validatedMember;
  Membership? _validatedMembership;
  String? _message;
  bool _isError = false;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  void _validateCode() {
    final store = context.read<AppStore>();
    final member = store.getMemberByCode(_codeController.text);

    if (member == null) {
      setState(() {
        _validatedMember = null;
        _validatedMembership = null;
        _message = 'Kode member tidak ditemukan.';
        _isError = true;
      });
      return;
    }

    final membership = store.activeMembershipForMember(member.id);
    if (membership == null) {
      setState(() {
        _validatedMember = member;
        _validatedMembership = null;
        _message = 'Member ditemukan, tetapi membership sedang tidak aktif.';
        _isError = true;
      });
      return;
    }

    setState(() {
      _validatedMember = member;
      _validatedMembership = membership;
      _message = 'Member valid dan siap check-in.';
      _isError = false;
    });
  }

  Future<void> _processCheckIn() async {
    final result = await context.read<AppStore>().processCheckIn(
          _codeController.text,
        );

    if (!mounted) return;

    if (result != null) {
      setState(() {
        _message = result;
        _isError = true;
      });
      return;
    }

    setState(() {
      _message = 'Check-in berhasil disimpan.';
      _isError = false;
      _codeController.clear();
      _validatedMember = null;
      _validatedMembership = null;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Check-in berhasil dicatat.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final todaysCheckins = store.checkins.take(8).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Scan QR / Input Kode Member',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Versi MVP menggunakan input kode member sebagai hasil scan QR agar mudah dijalankan di emulator.',
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  TextField(
                    controller: _codeController,
                    textCapitalization: TextCapitalization.characters,
                    decoration: const InputDecoration(
                      labelText: 'Kode Member',
                      hintText: 'Contoh: GYM001',
                      prefixIcon: Icon(Icons.qr_code_outlined),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      OutlinedButton.icon(
                        onPressed: _validateCode,
                        icon: const Icon(Icons.search),
                        label: const Text('Validasi'),
                      ),
                      FilledButton.icon(
                        onPressed: _processCheckIn,
                        icon: const Icon(Icons.login),
                        label: const Text('Simpan Check-in'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (_message != null)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: _isError
                            ? Colors.red.withOpacity(0.08)
                            : Colors.green.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(_message!),
                    ),
                  if (_validatedMember != null) ...[
                    const SizedBox(height: 16),
                    _ValidatedMemberCard(
                      member: _validatedMember!,
                      membership: _validatedMembership,
                    ),
                  ],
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
                    'Check-in Terbaru',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 12),
                  if (todaysCheckins.isEmpty)
                    const Text('Belum ada check-in.')
                  else
                    ...todaysCheckins.map((record) {
                      final member = store.getMemberById(record.memberId);
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const CircleAvatar(
                          child: Icon(Icons.person_outline),
                        ),
                        title: Text(member?.name ?? 'Member'),
                        subtitle: Text(formatDateTime(record.checkInTime)),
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

class _ValidatedMemberCard extends StatelessWidget {
  final Member member;
  final Membership? membership;

  const _ValidatedMemberCard({
    required this.member,
    required this.membership,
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
            member.name,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 6),
          Text('${member.memberCode} · ${member.email}'),
          const SizedBox(height: 10),
          if (membership != null) ...[
            const StatusChip(label: 'Aktif'),
            const SizedBox(height: 8),
            Text('Berlaku sampai ${formatDate(membership!.endDate)}'),
          ] else
            const StatusChip(label: 'Nonaktif'),
        ],
      ),
    );
  }
}
