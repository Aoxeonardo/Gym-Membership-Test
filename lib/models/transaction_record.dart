class TransactionRecord {
  final String id;
  final String invoiceNo;
  final String memberId;
  final String memberName;
  final String memberCode;
  final String packageId;
  final String packageName;
  final int quantity;
  final double unitPrice;
  final double totalAmount;
  final String paymentMethod;
  final String status;
  final DateTime createdAt;
  final String? membershipId;

  const TransactionRecord({
    required this.id,
    required this.invoiceNo,
    required this.memberId,
    required this.memberName,
    required this.memberCode,
    required this.packageId,
    required this.packageName,
    required this.quantity,
    required this.unitPrice,
    required this.totalAmount,
    required this.paymentMethod,
    required this.status,
    required this.createdAt,
    required this.membershipId,
  });

  factory TransactionRecord.fromJson(Map<String, dynamic> json) {
    return TransactionRecord(
      id: json['id'] as String,
      invoiceNo: json['invoiceNo'] as String,
      memberId: json['memberId'] as String,
      memberName: json['memberName'] as String? ?? '',
      memberCode: json['memberCode'] as String? ?? '',
      packageId: json['packageId'] as String,
      packageName: json['packageName'] as String? ?? '',
      quantity: (json['quantity'] as num).toInt(),
      unitPrice: (json['unitPrice'] as num).toDouble(),
      totalAmount: (json['totalAmount'] as num).toDouble(),
      paymentMethod: json['paymentMethod'] as String,
      status: json['status'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      membershipId: json['membershipId'] as String?,
    );
  }
}
