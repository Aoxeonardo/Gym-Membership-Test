import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/app_store.dart';
import 'admin_dashboard_page.dart';
import 'checkin_page.dart';
import 'membership_page.dart';
import 'members_page.dart';
import 'notifications_page.dart';
import 'packages_page.dart';
import 'profile_page.dart';

enum AdminSection {
  dashboard,
  members,
  packages,
  memberships,
  checkin,
  notifications,
  profile,
}

class AdminShell extends StatefulWidget {
  const AdminShell({super.key});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  AdminSection _selectedSection = AdminSection.dashboard;

  String get _title {
    switch (_selectedSection) {
      case AdminSection.dashboard:
        return 'Dashboard Admin';
      case AdminSection.members:
        return 'Data Member';
      case AdminSection.packages:
        return 'Paket Membership';
      case AdminSection.memberships:
        return 'Aktivasi Membership';
      case AdminSection.checkin:
        return 'QR Check-in';
      case AdminSection.notifications:
        return 'Notifikasi';
      case AdminSection.profile:
        return 'Profil Admin';
    }
  }

  Widget _buildBody() {
    switch (_selectedSection) {
      case AdminSection.dashboard:
        return const AdminDashboardPage();
      case AdminSection.members:
        return const MembersPage();
      case AdminSection.packages:
        return const PackagesPage();
      case AdminSection.memberships:
        return const MembershipPage();
      case AdminSection.checkin:
        return const CheckInPage();
      case AdminSection.notifications:
        return const NotificationsPage();
      case AdminSection.profile:
        return const AdminProfilePage();
    }
  }

  void _changeSection(AdminSection section) {
    Navigator.pop(context);
    setState(() {
      _selectedSection = section;
    });
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();

    return Scaffold(
      appBar: AppBar(
        title: Text(_title),
      ),
      drawer: Drawer(
        child: ListView(
          children: [
            UserAccountsDrawerHeader(
              accountName: const Text(AppStore.adminName),
              accountEmail: const Text(AppStore.adminEmail),
              currentAccountPicture: const CircleAvatar(
                child: Icon(Icons.admin_panel_settings_outlined),
              ),
              otherAccountsPictures: [
                if (store.unreadNotificationCount > 0)
                  CircleAvatar(
                    child: Text('${store.unreadNotificationCount}'),
                  ),
              ],
            ),
            _DrawerTile(
              icon: Icons.dashboard_outlined,
              title: 'Dashboard',
              selected: _selectedSection == AdminSection.dashboard,
              onTap: () => _changeSection(AdminSection.dashboard),
            ),
            _DrawerTile(
              icon: Icons.people_outline,
              title: 'Data Member',
              selected: _selectedSection == AdminSection.members,
              onTap: () => _changeSection(AdminSection.members),
            ),
            _DrawerTile(
              icon: Icons.inventory_2_outlined,
              title: 'Paket Membership',
              selected: _selectedSection == AdminSection.packages,
              onTap: () => _changeSection(AdminSection.packages),
            ),
            _DrawerTile(
              icon: Icons.event_available_outlined,
              title: 'Aktivasi Membership',
              selected: _selectedSection == AdminSection.memberships,
              onTap: () => _changeSection(AdminSection.memberships),
            ),
            _DrawerTile(
              icon: Icons.qr_code_scanner_outlined,
              title: 'QR Check-in',
              selected: _selectedSection == AdminSection.checkin,
              onTap: () => _changeSection(AdminSection.checkin),
            ),
            _DrawerTile(
              icon: Icons.notifications_outlined,
              title: 'Notifikasi',
              selected: _selectedSection == AdminSection.notifications,
              trailing: store.unreadNotificationCount > 0
                  ? CircleAvatar(
                      radius: 12,
                      child: Text(
                        '${store.unreadNotificationCount}',
                        style: const TextStyle(fontSize: 12),
                      ),
                    )
                  : null,
              onTap: () => _changeSection(AdminSection.notifications),
            ),
            _DrawerTile(
              icon: Icons.person_outline,
              title: 'Profil',
              selected: _selectedSection == AdminSection.profile,
              onTap: () => _changeSection(AdminSection.profile),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Logout'),
              onTap: () {
                Navigator.pop(context);
                context.read<AppStore>().logout();
              },
            ),
          ],
        ),
      ),
      body: SafeArea(child: _buildBody()),
    );
  }
}

class _DrawerTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool selected;
  final Widget? trailing;
  final VoidCallback onTap;

  const _DrawerTile({
    required this.icon,
    required this.title,
    required this.selected,
    required this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      selected: selected,
      trailing: trailing,
      onTap: onTap,
    );
  }
}
