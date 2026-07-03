import 'package:flutter/material.dart';

import 'history_page.dart';
import 'member_home_page.dart';
import 'my_qr_page.dart';
import 'profile_page.dart';
import 'purchase_page.dart';

class MemberShell extends StatefulWidget {
  const MemberShell({super.key});

  @override
  State<MemberShell> createState() => _MemberShellState();
}

class _MemberShellState extends State<MemberShell> {
  int _currentIndex = 0;

  String get _title {
    switch (_currentIndex) {
      case 0:
        return 'Home Member';
      case 1:
        return 'Beli Paket';
      case 2:
        return 'QR Saya';
      case 3:
        return 'Riwayat Check-in';
      default:
        return 'Profil';
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = const [
      MemberHomePage(),
      PurchasePage(),
      MyQrPage(),
      HistoryPage(),
      MemberProfilePage(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(_title),
      ),
      body: SafeArea(
        child: IndexedStack(
          index: _currentIndex,
          children: pages,
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (value) {
          setState(() {
            _currentIndex = value;
          });
        },
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_cart_outlined),
            label: 'Beli',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.qr_code_outlined),
            label: 'QR Saya',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history),
            label: 'History',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
