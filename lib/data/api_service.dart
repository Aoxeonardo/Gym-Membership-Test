import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/app_notification.dart';
import '../models/check_in_record.dart';
import '../models/member.dart';
import '../models/membership.dart';
import '../models/membership_package.dart';
import '../models/transaction_record.dart';

class ApiException implements Exception {
  final String message;
  ApiException(this.message);

  @override
  String toString() => message;
}

class ApiService {
  static const String baseUrl = 'http://10.33.58.244/gym_api';

  static const Duration _timeout = Duration(seconds: 10);

  // ---- Mapping nilai DB <-> UI -------------------------------------------

  static String _genderToUi(String dbValue) {
    switch (dbValue) {
      case 'female':
        return 'Perempuan';
      case 'male':
        return 'Laki-laki';
      default:
        return dbValue;
    }
  }

  static String _genderToDb(String uiValue) {
    switch (uiValue) {
      case 'Perempuan':
        return 'female';
      case 'Laki-laki':
        return 'male';
      default:
        return uiValue;
    }
  }

  static String _methodToUi(String dbValue) {
    switch (dbValue) {
      case 'qr_code':
        return 'QR Code';
      case 'manual':
        return 'Manual';
      default:
        return dbValue;
    }
  }

  static String _ymd(DateTime date) {
    return date.toIso8601String().split('T').first;
  }

  // ---- Builder model dari JSON (dengan mapping) --------------------------

  static Member memberFromJson(Map<String, dynamic> json) {
    final mapped = Map<String, dynamic>.from(json);
    mapped['gender'] = _genderToUi(json['gender'] as String);
    return Member.fromJson(mapped);
  }

  static CheckInRecord _checkinFromJson(Map<String, dynamic> json) {
    final mapped = Map<String, dynamic>.from(json);
    mapped['method'] = _methodToUi(json['method'] as String);
    return CheckInRecord.fromJson(mapped);
  }

  // ---- HTTP helper -------------------------------------------------------

  Future<dynamic> _get(String path) async {
    final response =
        await http.get(Uri.parse('$baseUrl/$path')).timeout(_timeout);
    if (response.statusCode != 200) {
      throw ApiException('Server error ${response.statusCode}');
    }
    return jsonDecode(response.body);
  }

  Future<Map<String, dynamic>> _post(
      String path, Map<String, String> body) async {
    final response = await http
        .post(Uri.parse('$baseUrl/$path'), body: body)
        .timeout(_timeout);
    if (response.statusCode != 200) {
      throw ApiException('Server error ${response.statusCode}');
    }
    return Map<String, dynamic>.from(jsonDecode(response.body) as Map);
  }

  // ---- Auth (hak akses) --------------------------------------------------

  /// Mengembalikan map response login mentah: {status, role, adminId/name/member}.
  Future<Map<String, dynamic>> login(String email, String password) {
    return _post('login.php', {'username': email, 'password': password});
  }

  // ---- Read (data master, transaksi, report) -----------------------------

  Future<List<Member>> getMembers() async {
    final data = await _get('get_members.php') as List<dynamic>;
    return data
        .map((e) => memberFromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<List<MembershipPackage>> getPackages() async {
    final data = await _get('get_packages.php') as List<dynamic>;
    return data
        .map((e) =>
            MembershipPackage.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<List<Membership>> getMemberships() async {
    final data = await _get('get_memberships.php') as List<dynamic>;
    return data
        .map((e) => Membership.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<List<CheckInRecord>> getCheckins() async {
    final data = await _get('get_checkins.php') as List<dynamic>;
    return data
        .map((e) => _checkinFromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<List<AppNotification>> getNotifications() async {
    final data = await _get('get_notifications.php') as List<dynamic>;
    return data
        .map((e) => AppNotification.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  // ---- Write: members (data master) --------------------------------------

  Future<Member> insertMember({
    required String name,
    required String email,
    required String password,
    required String phone,
    required String gender,
    required DateTime birthDate,
    required String address,
  }) async {
    final res = await _post('insert_member.php', {
      'name': name,
      'email': email,
      'password': password,
      'phone': phone,
      'gender': _genderToDb(gender),
      'birthDate': _ymd(birthDate),
      'address': address,
    });
    if (res['status'] != 'success') {
      throw ApiException(res['message'] as String? ?? 'Gagal menambah member.');
    }
    return memberFromJson(Map<String, dynamic>.from(res['member'] as Map));
  }

  Future<void> updateMember(Member member) async {
    final res = await _post('update_member.php', {
      'id': member.id,
      'name': member.name,
      'email': member.email,
      'phone': member.phone,
      'gender': _genderToDb(member.gender),
      'birthDate': _ymd(member.birthDate),
      'address': member.address,
      'isActive': member.isActive ? '1' : '0',
      'password': member.password, // kosong = tidak diubah
    });
    if (res['status'] != 'success') {
      throw ApiException(res['message'] as String? ?? 'Gagal mengubah member.');
    }
  }

  Future<void> deleteMember(String id) async {
    final res = await _post('delete_member.php', {'id': id});
    if (res['status'] != 'success') {
      throw ApiException(res['message'] as String? ?? 'Gagal menghapus member.');
    }
  }

  // ---- Write: packages (data master) -------------------------------------

  Future<MembershipPackage> insertPackage({
    required String name,
    required int durationDays,
    required double price,
    required String description,
    required bool isActive,
    String? adminId,
  }) async {
    final res = await _post('insert_package.php', {
      'name': name,
      'durationDays': durationDays.toString(),
      'price': price.toString(),
      'description': description,
      'isActive': isActive ? '1' : '0',
      'adminId': adminId ?? '',
    });
    if (res['status'] != 'success') {
      throw ApiException(res['message'] as String? ?? 'Gagal menambah paket.');
    }
    return MembershipPackage.fromJson(
        Map<String, dynamic>.from(res['package'] as Map));
  }

  Future<void> updatePackage(MembershipPackage package) async {
    final res = await _post('update_package.php', {
      'id': package.id,
      'name': package.name,
      'durationDays': package.durationDays.toString(),
      'price': package.price.toString(),
      'description': package.description,
      'isActive': package.isActive ? '1' : '0',
    });
    if (res['status'] != 'success') {
      throw ApiException(res['message'] as String? ?? 'Gagal mengubah paket.');
    }
  }

  Future<void> deletePackage(String id) async {
    final res = await _post('delete_package.php', {'id': id});
    if (res['status'] != 'success') {
      throw ApiException(
          res['message'] as String? ?? 'Gagal menghapus paket.');
    }
  }

  // ---- Write: memberships & check-in (transaksi) -------------------------

  Future<Membership> insertMembership({
    required String memberId,
    required String packageId,
    required String? assignedBy,
    required DateTime startDate,
    required DateTime endDate,
    required double priceAtPurchase,
  }) async {
    final res = await _post('insert_membership.php', {
      'memberId': memberId,
      'packageId': packageId,
      'assignedBy': assignedBy ?? '',
      'startDate': _ymd(startDate),
      'endDate': _ymd(endDate),
      'priceAtPurchase': priceAtPurchase.toString(),
    });
    if (res['status'] != 'success') {
      throw ApiException(
          res['message'] as String? ?? 'Gagal membuat membership.');
    }
    return Membership.fromJson(
        Map<String, dynamic>.from(res['membership'] as Map));
  }

  Future<CheckInRecord> insertCheckin({
    required String memberId,
    required String membershipId,
    String method = 'qr_code',
    String status = 'success',
    String note = 'Check-in berhasil',
  }) async {
    final res = await _post('insert_checkin.php', {
      'memberId': memberId,
      'membershipId': membershipId,
      'method': method,
      'status': status,
      'note': note,
    });
    if (res['status'] != 'success') {
      throw ApiException(res['message'] as String? ?? 'Gagal mencatat check-in.');
    }
    return _checkinFromJson(Map<String, dynamic>.from(res['checkin'] as Map));
  }

  // ---- Transaksi pembelian paket -----------------------------------------

  Future<List<TransactionRecord>> getTransactions({String? memberId}) async {
    final path = (memberId == null || memberId.isEmpty)
        ? 'get_transactions.php'
        : 'get_transactions.php?memberId=$memberId';
    final data = await _get(path) as List<dynamic>;
    return data
        .map((e) =>
            TransactionRecord.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<TransactionRecord> insertTransaction({
    required String memberId,
    required String packageId,
    required int quantity,
    required String paymentMethod,
  }) async {
    final res = await _post('insert_transaction.php', {
      'memberId': memberId,
      'packageId': packageId,
      'quantity': quantity.toString(),
      'paymentMethod': paymentMethod,
    });
    if (res['status'] != 'success') {
      throw ApiException(
          res['message'] as String? ?? 'Gagal memproses transaksi.');
    }
    return TransactionRecord.fromJson(
        Map<String, dynamic>.from(res['transaction'] as Map));
  }

  // ---- Notifikasi --------------------------------------------------------

  Future<void> markNotificationRead(String id) async {
    await _post('mark_notification_read.php', {'id': id});
  }
}
