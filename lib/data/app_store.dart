import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_notification.dart';
import '../models/check_in_record.dart';
import '../models/member.dart';
import '../models/membership.dart';
import '../models/membership_package.dart';
import '../models/user_role.dart';
import 'sample_data.dart';

class AppStore extends ChangeNotifier {
  static const adminEmail = 'admin@gymfit.com';
  static const adminPassword = 'admin123';
  static const adminName = 'Admin Gym';

  SharedPreferences? _prefs;

  bool isInitialized = false;
  UserRole? currentRole;
  Member? currentMember;

  final List<Member> _members = [];
  final List<MembershipPackage> _packages = [];
  final List<Membership> _memberships = [];
  final List<CheckInRecord> _checkins = [];
  final List<AppNotification> _notifications = [];

  List<Member> get members => List.unmodifiable(_members);
  List<MembershipPackage> get packages => List.unmodifiable(_packages);
  List<Membership> get memberships {
    final items = List<Membership>.from(_memberships)
      ..sort((a, b) => b.startDate.compareTo(a.startDate));
    return List.unmodifiable(items);
  }

  List<CheckInRecord> get checkins {
    final items = List<CheckInRecord>.from(_checkins)
      ..sort((a, b) => b.checkInTime.compareTo(a.checkInTime));
    return List.unmodifiable(items);
  }

  List<AppNotification> get notifications {
    final items = List<AppNotification>.from(_notifications)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return List.unmodifiable(items);
  }

  List<MembershipPackage> get activePackages {
    return _packages.where((item) => item.isActive).toList()
      ..sort((a, b) => a.durationDays.compareTo(b.durationDays));
  }

  int get unreadNotificationCount {
    return _notifications.where((item) => !item.isRead).length;
  }

  Future<void> initialize() async {
    _prefs = await SharedPreferences.getInstance();

    final seedMembers = SampleData.members();
    final seedPackages = SampleData.packages();
    final seedMemberships = SampleData.memberships(seedPackages, seedMembers);
    final seedCheckins = SampleData.checkins(seedMembers, seedMemberships);

    _members
      ..clear()
      ..addAll(_readList(
        key: 'members',
        fallback: seedMembers,
        builder: Member.fromJson,
      ));

    _packages
      ..clear()
      ..addAll(_readList(
        key: 'packages',
        fallback: seedPackages,
        builder: MembershipPackage.fromJson,
      ));

    _memberships
      ..clear()
      ..addAll(_readList(
        key: 'memberships',
        fallback: seedMemberships,
        builder: Membership.fromJson,
      ));

    _checkins
      ..clear()
      ..addAll(_readList(
        key: 'checkins',
        fallback: seedCheckins,
        builder: CheckInRecord.fromJson,
      ));

    _notifications
      ..clear()
      ..addAll(_readList(
        key: 'notifications',
        fallback: SampleData.notifications(),
        builder: AppNotification.fromJson,
      ));

    _refreshNotifications();
    await _saveAll();
    isInitialized = true;
    notifyListeners();
  }

  List<T> _readList<T>({
    required String key,
    required List<T> fallback,
    required T Function(Map<String, dynamic> json) builder,
  }) {
    final raw = _prefs?.getString(key);
    if (raw == null || raw.isEmpty) {
      return fallback;
    }

    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((item) => builder(Map<String, dynamic>.from(item as Map)))
        .toList();
  }

  Future<void> _saveAll() async {
    await _prefs?.setString(
      'members',
      jsonEncode(_members.map((item) => item.toJson()).toList()),
    );
    await _prefs?.setString(
      'packages',
      jsonEncode(_packages.map((item) => item.toJson()).toList()),
    );
    await _prefs?.setString(
      'memberships',
      jsonEncode(_memberships.map((item) => item.toJson()).toList()),
    );
    await _prefs?.setString(
      'checkins',
      jsonEncode(_checkins.map((item) => item.toJson()).toList()),
    );
    await _prefs?.setString(
      'notifications',
      jsonEncode(_notifications.map((item) => item.toJson()).toList()),
    );
  }

  DateTime _dateOnly(DateTime value) {
    return DateTime(value.year, value.month, value.day);
  }

  String _generateId(String prefix) {
    return '$prefix${DateTime.now().microsecondsSinceEpoch}';
  }

  String _generateMemberCode() {
    int maxNumber = 0;
    for (final member in _members) {
      final digits = member.memberCode.replaceAll(RegExp(r'[^0-9]'), '');
      final parsed = int.tryParse(digits) ?? 0;
      if (parsed > maxNumber) {
        maxNumber = parsed;
      }
    }
    final next = maxNumber + 1;
    return 'GYM${next.toString().padLeft(3, '0')}';
  }

  String? login(String email, String password) {
    final normalizedEmail = email.trim().toLowerCase();

    if (normalizedEmail == adminEmail && password == adminPassword) {
      currentRole = UserRole.admin;
      currentMember = null;
      notifyListeners();
      return null;
    }

    Member? foundMember;
    for (final member in _members) {
      if (member.email.toLowerCase() == normalizedEmail &&
          member.password == password &&
          member.isActive) {
        foundMember = member;
        break;
      }
    }

    if (foundMember == null) {
      return 'Email atau password salah.';
    }

    currentRole = UserRole.member;
    currentMember = foundMember;
    notifyListeners();
    return null;
  }

  void logout() {
    currentRole = null;
    currentMember = null;
    notifyListeners();
  }

  Member? getMemberById(String memberId) {
    for (final member in _members) {
      if (member.id == memberId) {
        return member;
      }
    }
    return null;
  }

  MembershipPackage? getPackageById(String packageId) {
    for (final package in _packages) {
      if (package.id == packageId) {
        return package;
      }
    }
    return null;
  }

  Member? getMemberByCode(String code) {
    final normalized = code.trim().toUpperCase();
    for (final member in _members) {
      if (member.memberCode.toUpperCase() == normalized) {
        return member;
      }
    }
    return null;
  }

  String membershipStatus(Membership membership) {
    final today = _dateOnly(DateTime.now());
    final start = _dateOnly(membership.startDate);
    final end = _dateOnly(membership.endDate);

    if (today.isBefore(start)) {
      return 'scheduled';
    }
    if (today.isAfter(end)) {
      return 'expired';
    }
    return 'active';
  }

  String membershipStatusLabel(Membership membership) {
    switch (membershipStatus(membership)) {
      case 'active':
        return 'Aktif';
      case 'scheduled':
        return 'Terjadwal';
      default:
        return 'Kedaluwarsa';
    }
  }

  Membership? activeMembershipForMember(String memberId) {
    final items = _memberships
        .where(
          (item) =>
              item.memberId == memberId && membershipStatus(item) == 'active',
        )
        .toList()
      ..sort((a, b) => b.endDate.compareTo(a.endDate));

    return items.isEmpty ? null : items.first;
  }

  Membership? nextScheduledMembershipForMember(String memberId) {
    final items = _memberships
        .where(
          (item) =>
              item.memberId == memberId &&
              membershipStatus(item) == 'scheduled',
        )
        .toList()
      ..sort((a, b) => a.startDate.compareTo(b.startDate));

    return items.isEmpty ? null : items.first;
  }

  List<Membership> membershipsForMember(String memberId) {
    return _memberships.where((item) => item.memberId == memberId).toList()
      ..sort((a, b) => b.startDate.compareTo(a.startDate));
  }

  List<CheckInRecord> checkInsForMember(String memberId) {
    return _checkins.where((item) => item.memberId == memberId).toList()
      ..sort((a, b) => b.checkInTime.compareTo(a.checkInTime));
  }

  int get activeMembersCount {
    final activeIds = _memberships
        .where((item) => membershipStatus(item) == 'active')
        .map((item) => item.memberId)
        .toSet();
    return activeIds.length;
  }

  int get newMembersThisMonth {
    final now = DateTime.now();
    return _members
        .where(
          (item) =>
              item.joinDate.year == now.year && item.joinDate.month == now.month,
        )
        .length;
  }

  int daysUntil(DateTime endDate) {
    return _dateOnly(endDate).difference(_dateOnly(DateTime.now())).inDays;
  }

  int get expiringSoonCount {
    return _memberships.where((item) {
      final remaining = daysUntil(item.endDate);
      return membershipStatus(item) == 'active' && remaining >= 0 && remaining <= 7;
    }).length;
  }

  int get todayCheckInsCount {
    final today = _dateOnly(DateTime.now());
    return _checkins.where((item) => _dateOnly(item.checkInTime) == today).length;
  }

  String memberStatusLabel(String memberId) {
    if (activeMembershipForMember(memberId) != null) {
      return 'Aktif';
    }
    if (nextScheduledMembershipForMember(memberId) != null) {
      return 'Terjadwal';
    }
    return 'Nonaktif';
  }

  Future<String?> addMember({
    required String name,
    required String email,
    required String password,
    required String phone,
    required String gender,
    required DateTime birthDate,
    required String address,
  }) async {
    for (final member in _members) {
      if (member.email.toLowerCase() == email.trim().toLowerCase()) {
        return 'Email sudah digunakan.';
      }
    }

    _members.add(
      Member(
        id: _generateId('member_'),
        name: name.trim(),
        email: email.trim().toLowerCase(),
        password: password.trim(),
        phone: phone.trim(),
        gender: gender,
        birthDate: birthDate,
        address: address.trim(),
        joinDate: DateTime.now(),
        memberCode: _generateMemberCode(),
        isActive: true,
      ),
    );

    await _saveAll();
    notifyListeners();
    return null;
  }

  Future<String?> updateMember(Member updatedMember) async {
    for (final member in _members) {
      if (member.id != updatedMember.id &&
          member.email.toLowerCase() == updatedMember.email.toLowerCase()) {
        return 'Email sudah dipakai member lain.';
      }
    }

    final index = _members.indexWhere((item) => item.id == updatedMember.id);
    if (index == -1) {
      return 'Member tidak ditemukan.';
    }

    _members[index] = updatedMember;

    if (currentMember?.id == updatedMember.id) {
      currentMember = updatedMember;
    }

    await _saveAll();
    notifyListeners();
    return null;
  }

  Future<void> deleteMember(String memberId) async {
    _members.removeWhere((item) => item.id == memberId);
    _memberships.removeWhere((item) => item.memberId == memberId);
    _checkins.removeWhere((item) => item.memberId == memberId);
    _notifications.removeWhere((item) => item.memberId == memberId);

    if (currentMember?.id == memberId) {
      currentMember = null;
      currentRole = null;
    }

    await _saveAll();
    notifyListeners();
  }

  Future<void> addPackage({
    required String name,
    required int durationDays,
    required double price,
    required String description,
    required bool isActive,
  }) async {
    _packages.add(
      MembershipPackage(
        id: _generateId('package_'),
        name: name.trim(),
        durationDays: durationDays,
        price: price,
        description: description.trim(),
        isActive: isActive,
      ),
    );

    await _saveAll();
    notifyListeners();
  }

  Future<void> updatePackage(MembershipPackage updatedPackage) async {
    final index = _packages.indexWhere((item) => item.id == updatedPackage.id);
    if (index == -1) {
      return;
    }

    _packages[index] = updatedPackage;
    await _saveAll();
    notifyListeners();
  }

  Future<String?> deletePackage(String packageId) async {
    final hasReference = _memberships.any((item) => item.packageId == packageId);
    if (hasReference) {
      return 'Paket tidak bisa dihapus karena sudah dipakai membership.';
    }

    _packages.removeWhere((item) => item.id == packageId);
    await _saveAll();
    notifyListeners();
    return null;
  }

  Future<String?> createMembership({
    required String memberId,
    required String packageId,
  }) async {
    final selectedPackage = getPackageById(packageId);
    final selectedMember = getMemberById(memberId);

    if (selectedPackage == null || selectedMember == null) {
      return 'Data member atau paket tidak ditemukan.';
    }

    if (!selectedPackage.isActive) {
      return 'Paket sedang tidak aktif.';
    }

    DateTime latestEndDate = _dateOnly(DateTime.now());
    final memberMemberships = _memberships.where((item) => item.memberId == memberId);

    bool hasExisting = false;
    for (final membership in memberMemberships) {
      hasExisting = true;
      if (_dateOnly(membership.endDate).isAfter(latestEndDate)) {
        latestEndDate = _dateOnly(membership.endDate);
      }
    }

    final today = _dateOnly(DateTime.now());
    final startDate = hasExisting && !latestEndDate.isBefore(today)
        ? latestEndDate.add(const Duration(days: 1))
        : today;

    final endDate = startDate.add(Duration(days: selectedPackage.durationDays - 1));

    _memberships.add(
      Membership(
        id: _generateId('membership_'),
        memberId: memberId,
        packageId: packageId,
        startDate: _dateOnly(startDate),
        endDate: _dateOnly(endDate),
        priceAtPurchase: selectedPackage.price,
      ),
    );

    _refreshNotifications();
    await _saveAll();
    notifyListeners();
    return null;
  }

  Future<String?> processCheckIn(String memberCode) async {
    final member = getMemberByCode(memberCode);
    if (member == null) {
      return 'Kode member tidak ditemukan.';
    }

    final membership = activeMembershipForMember(member.id);
    if (membership == null) {
      return 'Membership member ini sedang tidak aktif.';
    }

    _checkins.insert(
      0,
      CheckInRecord(
        id: _generateId('checkin_'),
        memberId: member.id,
        membershipId: membership.id,
        checkInTime: DateTime.now(),
        method: 'QR Manual',
        status: 'Berhasil',
        note: 'Check-in berhasil',
      ),
    );

    await _saveAll();
    notifyListeners();
    return null;
  }

  Future<void> markNotificationAsRead(String notificationId) async {
    final index = _notifications.indexWhere((item) => item.id == notificationId);
    if (index == -1) {
      return;
    }

    _notifications[index] = _notifications[index].copyWith(isRead: true);
    await _saveAll();
    notifyListeners();
  }

  Future<void> markAllNotificationsAsRead() async {
    for (int index = 0; index < _notifications.length; index++) {
      _notifications[index] = _notifications[index].copyWith(isRead: true);
    }
    await _saveAll();
    notifyListeners();
  }

  void _refreshNotifications() {
    final existingReadMap = <String, bool>{};
    for (final notification in _notifications) {
      existingReadMap[notification.id] = notification.isRead;
    }

    _notifications.clear();

    for (final membership in _memberships) {
      if (membershipStatus(membership) != 'active') {
        continue;
      }

      final remainingDays = daysUntil(membership.endDate);
      if (remainingDays < 0 || remainingDays > 7) {
        continue;
      }

      final member = getMemberById(membership.memberId);
      if (member == null) {
        continue;
      }

      final notificationId = 'notif_${membership.id}';
      _notifications.add(
        AppNotification(
          id: notificationId,
          memberId: member.id,
          title: 'Membership akan habis',
          message:
              '${member.name} (${member.memberCode}) tersisa $remainingDays hari sebelum masa aktif berakhir.',
          type: 'membership_expiry',
          isRead: existingReadMap[notificationId] ?? false,
          createdAt: DateTime.now(),
        ),
      );
    }
  }
}
