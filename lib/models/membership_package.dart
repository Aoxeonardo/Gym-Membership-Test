class MembershipPackage {
  final String id;
  final String name;
  final int durationDays;
  final double price;
  final String description;
  final bool isActive;

  const MembershipPackage({
    required this.id,
    required this.name,
    required this.durationDays,
    required this.price,
    required this.description,
    required this.isActive,
  });

  MembershipPackage copyWith({
    String? id,
    String? name,
    int? durationDays,
    double? price,
    String? description,
    bool? isActive,
  }) {
    return MembershipPackage(
      id: id ?? this.id,
      name: name ?? this.name,
      durationDays: durationDays ?? this.durationDays,
      price: price ?? this.price,
      description: description ?? this.description,
      isActive: isActive ?? this.isActive,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'durationDays': durationDays,
      'price': price,
      'description': description,
      'isActive': isActive,
    };
  }

  factory MembershipPackage.fromJson(Map<String, dynamic> json) {
    return MembershipPackage(
      id: json['id'] as String,
      name: json['name'] as String,
      durationDays: json['durationDays'] as int,
      price: (json['price'] as num).toDouble(),
      description: json['description'] as String,
      isActive: json['isActive'] as bool,
    );
  }
}
