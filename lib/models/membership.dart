class Membership {
  final String id;
  final String memberId;
  final String packageId;
  final DateTime startDate;
  final DateTime endDate;
  final double priceAtPurchase;

  const Membership({
    required this.id,
    required this.memberId,
    required this.packageId,
    required this.startDate,
    required this.endDate,
    required this.priceAtPurchase,
  });

  Membership copyWith({
    String? id,
    String? memberId,
    String? packageId,
    DateTime? startDate,
    DateTime? endDate,
    double? priceAtPurchase,
  }) {
    return Membership(
      id: id ?? this.id,
      memberId: memberId ?? this.memberId,
      packageId: packageId ?? this.packageId,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      priceAtPurchase: priceAtPurchase ?? this.priceAtPurchase,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'memberId': memberId,
      'packageId': packageId,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'priceAtPurchase': priceAtPurchase,
    };
  }

  factory Membership.fromJson(Map<String, dynamic> json) {
    return Membership(
      id: json['id'] as String,
      memberId: json['memberId'] as String,
      packageId: json['packageId'] as String,
      startDate: DateTime.parse(json['startDate'] as String),
      endDate: DateTime.parse(json['endDate'] as String),
      priceAtPurchase: (json['priceAtPurchase'] as num).toDouble(),
    );
  }
}
