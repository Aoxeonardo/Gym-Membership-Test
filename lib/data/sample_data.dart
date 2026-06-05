import '../models/app_notification.dart';
import '../models/check_in_record.dart';
import '../models/member.dart';
import '../models/membership.dart';
import '../models/membership_package.dart';

class SampleData {
  static DateTime _dateOnly(DateTime value) {
    return DateTime(value.year, value.month, value.day);
  }

  static List<Member> members() {
    final now = DateTime.now();

    return [
      Member(
        id: 'member_1',
        name: 'Budi Santoso',
        email: 'budi@gym.com',
        password: 'member123',
        phone: '081234567890',
        gender: 'Laki-laki',
        birthDate: DateTime(1998, 5, 17),
        address: 'Jl. Merdeka No. 10, Jakarta',
        joinDate: now.subtract(const Duration(days: 40)),
        memberCode: 'GYM001',
        isActive: true,
      ),
      Member(
        id: 'member_2',
        name: 'Sinta Maharani',
        email: 'sinta@gym.com',
        password: 'member123',
        phone: '081298765432',
        gender: 'Perempuan',
        birthDate: DateTime(2000, 9, 11),
        address: 'Jl. Melati No. 21, Tangerang',
        joinDate: now.subtract(const Duration(days: 15)),
        memberCode: 'GYM002',
        isActive: true,
      ),
      Member(
        id: 'member_3',
        name: 'Andi Pratama',
        email: 'andi@gym.com',
        password: 'member123',
        phone: '081377766655',
        gender: 'Laki-laki',
        birthDate: DateTime(1997, 1, 28),
        address: 'Jl. Kenanga No. 8, Bekasi',
        joinDate: now.subtract(const Duration(days: 85)),
        memberCode: 'GYM003',
        isActive: true,
      ),
    ];
  }

  static List<MembershipPackage> packages() {
    return const [
      MembershipPackage(
        id: 'package_1',
        name: 'Bulanan',
        durationDays: 30,
        price: 150000,
        description: 'Paket gym 30 hari',
        isActive: true,
      ),
      MembershipPackage(
        id: 'package_2',
        name: '3 Bulan',
        durationDays: 90,
        price: 400000,
        description: 'Paket hemat untuk 90 hari',
        isActive: true,
      ),
      MembershipPackage(
        id: 'package_3',
        name: '6 Bulan',
        durationDays: 180,
        price: 750000,
        description: 'Paket jangka panjang 180 hari',
        isActive: true,
      ),
    ];
  }

  static List<Membership> memberships(
    List<MembershipPackage> packages,
    List<Member> members,
  ) {
    final today = _dateOnly(DateTime.now());

    return [
      Membership(
        id: 'membership_1',
        memberId: members[0].id,
        packageId: packages[0].id,
        startDate: today.subtract(const Duration(days: 25)),
        endDate: today.add(const Duration(days: 5)),
        priceAtPurchase: packages[0].price,
      ),
      Membership(
        id: 'membership_2',
        memberId: members[1].id,
        packageId: packages[1].id,
        startDate: today.subtract(const Duration(days: 15)),
        endDate: today.add(const Duration(days: 74)),
        priceAtPurchase: packages[1].price,
      ),
      Membership(
        id: 'membership_3',
        memberId: members[2].id,
        packageId: packages[0].id,
        startDate: today.subtract(const Duration(days: 45)),
        endDate: today.subtract(const Duration(days: 15)),
        priceAtPurchase: packages[0].price,
      ),
    ];
  }

  static List<CheckInRecord> checkins(
    List<Member> members,
    List<Membership> memberships,
  ) {
    final now = DateTime.now();

    return [
      CheckInRecord(
        id: 'checkin_1',
        memberId: members[0].id,
        membershipId: memberships[0].id,
        checkInTime: now.subtract(const Duration(hours: 2)),
        method: 'QR Manual',
        status: 'Berhasil',
        note: 'Check-in pagi',
      ),
      CheckInRecord(
        id: 'checkin_2',
        memberId: members[1].id,
        membershipId: memberships[1].id,
        checkInTime: now.subtract(const Duration(days: 1, hours: 1)),
        method: 'QR Manual',
        status: 'Berhasil',
        note: 'Latihan rutin',
      ),
      CheckInRecord(
        id: 'checkin_3',
        memberId: members[0].id,
        membershipId: memberships[0].id,
        checkInTime: now.subtract(const Duration(days: 2, hours: 3)),
        method: 'QR Manual',
        status: 'Berhasil',
        note: 'Sesi cardio',
      ),
    ];
  }

  static List<AppNotification> notifications() {
    return [];
  }
}
