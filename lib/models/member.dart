class Member {
  final String id;
  final String name;
  final String email;
  final String password;
  final String phone;
  final String gender;
  final DateTime birthDate;
  final String address;
  final DateTime joinDate;
  final String memberCode;
  final bool isActive;

  const Member({
    required this.id,
    required this.name,
    required this.email,
    required this.password,
    required this.phone,
    required this.gender,
    required this.birthDate,
    required this.address,
    required this.joinDate,
    required this.memberCode,
    required this.isActive,
  });

  Member copyWith({
    String? id,
    String? name,
    String? email,
    String? password,
    String? phone,
    String? gender,
    DateTime? birthDate,
    String? address,
    DateTime? joinDate,
    String? memberCode,
    bool? isActive,
  }) {
    return Member(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      password: password ?? this.password,
      phone: phone ?? this.phone,
      gender: gender ?? this.gender,
      birthDate: birthDate ?? this.birthDate,
      address: address ?? this.address,
      joinDate: joinDate ?? this.joinDate,
      memberCode: memberCode ?? this.memberCode,
      isActive: isActive ?? this.isActive,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'password': password,
      'phone': phone,
      'gender': gender,
      'birthDate': birthDate.toIso8601String(),
      'address': address,
      'joinDate': joinDate.toIso8601String(),
      'memberCode': memberCode,
      'isActive': isActive,
    };
  }

  factory Member.fromJson(Map<String, dynamic> json) {
    return Member(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      password: json['password'] as String,
      phone: json['phone'] as String,
      gender: json['gender'] as String,
      birthDate: DateTime.parse(json['birthDate'] as String),
      address: json['address'] as String,
      joinDate: DateTime.parse(json['joinDate'] as String),
      memberCode: json['memberCode'] as String,
      isActive: json['isActive'] as bool,
    );
  }
}
