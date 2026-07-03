import 'package:flutter/foundation.dart';

import '../models/app_notification.dart';
import '../models/check_in_record.dart';
import '../models/member.dart';
import '../models/membership.dart';
import '../models/membership_package.dart';
import '../models/transaction_record.dart';
import '../models/user_role.dart';
import 'api_service.dart';

class AppStore extends ChangeNotifier {
  static const adminEmail = 'admin@gymfit.com';
  static const adminPassword = 'admin123';
  static const adminName = 'Admin Gym';

  final ApiService _api = ApiService();

  bool isInitialized = false;
  bool isOnline = false; 
  UserRole? currentRole;
  Member? currentMember;
  String? currentAdminId;

  final List<Member> _members = [];
  final List<MembershipPackage> _packages = [];
  final List<Membership> _memberships = [];
  final List<CheckInRecord> _checkins = [];
  final List<AppNotification> _notifications = [];
  final List<TransactionRecord> _transactions = [];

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
    await _loadFromApi();
    _refreshNotifications();
    isInitialized = true;
    notifyListeners();
  }

  Future<bool> _loadFromApi() async {
    try {
      final results = await Future.wait([
        _api.getMembers(),
        _api.getPackages(),
        _api.getMemberships(),
        _api.getCheckins(),
        _api.getTransactions(),
      ]);

      _members
        ..clear()
        ..addAll(results[0] as List<Member>);
      _packages
        ..clear()
        ..addAll(results[1] as List<MembershipPackage>);
      _memberships
        ..clear()
        ..addAll(results[2] as List<Membership>);
      _checkins
        ..clear()
        ..addAll(results[3] as List<CheckInRecord>);
      _transactions
        ..clear()
        ..addAll(results[4] as List<TransactionRecord>);

      isOnline = true;
      return true;
    } catch (e) {
      debugPrint('Gagal memuat dari API: $e');
      isOnline = false;
      return false;
    }
  }

  Future<void> refreshFromApi() async {
    final ok = await _loadFromApi();
    if (ok) {
      _refreshNotifications();
      notifyListeners();
    }
  }

  DateTime _dateOnly(DateTime value) {
    return DateTime(value.year, value.month, value.day);
  }

  Future<String?> login(String email, String password) async {
    final normalizedEmail = email.trim().toLowerCase();

    try {
      final data = await _api.login(normalizedEmail, password);

      if (data['status'] == 'success') {
        final role = data['role'];

        if (role == 'admin') {
          currentRole = UserRole.admin;
          currentAdminId = data['adminId'] as String?;
          currentMember = null;
          await refreshFromApi();
          notifyListeners();
          return null;
        }

        if (role == 'member') {
          currentRole = UserRole.member;
          currentMember = ApiService.memberFromJson(
              Map<String, dynamic>.from(data['member'] as Map));
          await refreshFromApi();
          notifyListeners();
          return null;
        }
      }

      return 'Email atau password salah.';
    } catch (e) {
      return 'Tidak dapat terhubung ke server. Pastikan WiFi & server menyala.';
    }
  }

  void logout() {
    currentRole = null;
    currentMember = null;
    currentAdminId = null;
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

  List<TransactionRecord> get transactions {
    final items = List<TransactionRecord>.from(_transactions)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return List.unmodifiable(items);
  }

  List<TransactionRecord> transactionsForMember(String memberId) {
    return _transactions.where((item) => item.memberId == memberId).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  /// Member membeli paket (quantity = kelipatan durasi). Membership otomatis
  /// dibuat/diperpanjang di server. Mengembalikan error (null = sukses) dan
  /// data transaksi untuk nota/report.
  Future<({String? error, TransactionRecord? transaction})> createTransaction({
    required String packageId,
    required int quantity,
    required String paymentMethod,
  }) async {
    final member = currentMember;
    if (member == null) {
      return (error: 'Sesi member tidak ditemukan.', transaction: null);
    }

    try {
      final trx = await _api.insertTransaction(
        memberId: member.id,
        packageId: packageId,
        quantity: quantity,
        paymentMethod: paymentMethod,
      );
      // Sinkronkan ulang agar status membership & daftar transaksi ter-update.
      await refreshFromApi();
      return (error: null, transaction: trx);
    } on ApiException catch (e) {
      return (error: e.message, transaction: null);
    } catch (e) {
      return (
        error: 'Koneksi gagal. Pastikan server/database menyala.',
        transaction: null
      );
    }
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

    try {
      final created = await _api.insertMember(
        name: name.trim(),
        email: email.trim().toLowerCase(),
        password: password.trim(),
        phone: phone.trim(),
        gender: gender,
        birthDate: birthDate,
        address: address.trim(),
      );
      _members.add(created);
      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (e) {
      return 'Koneksi gagal. Pastikan server/database menyala.';
    }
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

    try {
      await _api.updateMember(updatedMember);
      _members[index] = updatedMember;

      if (currentMember?.id == updatedMember.id) {
        currentMember = updatedMember;
      }

      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (e) {
      return 'Koneksi gagal. Pastikan server/database menyala.';
    }
  }

  Future<void> deleteMember(String memberId) async {
    try {
      await _api.deleteMember(memberId);
    } catch (e) {
      debugPrint('Gagal menghapus member di server: $e');
      return;
    }

    _members.removeWhere((item) => item.id == memberId);
    _memberships.removeWhere((item) => item.memberId == memberId);
    _checkins.removeWhere((item) => item.memberId == memberId);
    _notifications.removeWhere((item) => item.memberId == memberId);

    if (currentMember?.id == memberId) {
      currentMember = null;
      currentRole = null;
    }

    notifyListeners();
  }

  Future<void> addPackage({
    required String name,
    required int durationDays,
    required double price,
    required String description,
    required bool isActive,
  }) async {
    try {
      final created = await _api.insertPackage(
        name: name.trim(),
        durationDays: durationDays,
        price: price,
        description: description.trim(),
        isActive: isActive,
        adminId: currentAdminId,
      );
      _packages.add(created);
      notifyListeners();
    } catch (e) {
      debugPrint('Gagal menambah paket di server: $e');
    }
  }

  Future<void> updatePackage(MembershipPackage updatedPackage) async {
    final index = _packages.indexWhere((item) => item.id == updatedPackage.id);
    if (index == -1) {
      return;
    }

    try {
      await _api.updatePackage(updatedPackage);
      _packages[index] = updatedPackage;
      notifyListeners();
    } catch (e) {
      debugPrint('Gagal mengubah paket di server: $e');
    }
  }

  Future<String?> deletePackage(String packageId) async {
    final hasReference = _memberships.any((item) => item.packageId == packageId);
    if (hasReference) {
      return 'Paket tidak bisa dihapus karena sudah dipakai membership.';
    }

    try {
      await _api.deletePackage(packageId);
      _packages.removeWhere((item) => item.id == packageId);
      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (e) {
      return 'Koneksi gagal. Pastikan server/database menyala.';
    }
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

    try {
      final created = await _api.insertMembership(
        memberId: memberId,
        packageId: packageId,
        assignedBy: currentAdminId,
        startDate: _dateOnly(startDate),
        endDate: _dateOnly(endDate),
        priceAtPurchase: selectedPackage.price,
      );
      _memberships.add(created);

      _refreshNotifications();
      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (e) {
      return 'Koneksi gagal. Pastikan server/database menyala.';
    }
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

    try {
      final created = await _api.insertCheckin(
        memberId: member.id,
        membershipId: membership.id,
      );
      _checkins.insert(0, created);

      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (e) {
      return 'Koneksi gagal. Pastikan server/database menyala.';
    }
  }

  Future<void> markNotificationAsRead(String notificationId) async {
    final index = _notifications.indexWhere((item) => item.id == notificationId);
    if (index == -1) {
      return;
    }

    _notifications[index] = _notifications[index].copyWith(isRead: true);
    notifyListeners();
  }

  Future<void> markAllNotificationsAsRead() async {
    for (int index = 0; index < _notifications.length; index++) {
      _notifications[index] = _notifications[index].copyWith(isRead: true);
    }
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
