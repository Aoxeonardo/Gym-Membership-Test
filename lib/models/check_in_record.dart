class CheckInRecord {
  final String id;
  final String memberId;
  final String membershipId;
  final DateTime checkInTime;
  final String method;
  final String status;
  final String note;

  const CheckInRecord({
    required this.id,
    required this.memberId,
    required this.membershipId,
    required this.checkInTime,
    required this.method,
    required this.status,
    required this.note,
  });

  CheckInRecord copyWith({
    String? id,
    String? memberId,
    String? membershipId,
    DateTime? checkInTime,
    String? method,
    String? status,
    String? note,
  }) {
    return CheckInRecord(
      id: id ?? this.id,
      memberId: memberId ?? this.memberId,
      membershipId: membershipId ?? this.membershipId,
      checkInTime: checkInTime ?? this.checkInTime,
      method: method ?? this.method,
      status: status ?? this.status,
      note: note ?? this.note,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'memberId': memberId,
      'membershipId': membershipId,
      'checkInTime': checkInTime.toIso8601String(),
      'method': method,
      'status': status,
      'note': note,
    };
  }

  factory CheckInRecord.fromJson(Map<String, dynamic> json) {
    return CheckInRecord(
      id: json['id'] as String,
      memberId: json['memberId'] as String,
      membershipId: json['membershipId'] as String,
      checkInTime: DateTime.parse(json['checkInTime'] as String),
      method: json['method'] as String,
      status: json['status'] as String,
      note: json['note'] as String,
    );
  }
}
