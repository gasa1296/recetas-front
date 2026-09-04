class Patient {
  final int? id;
  final String firstName;
  final String lastName;
  final String identification;
  final String email;
  final List<String> phone;
  final String gender;
  final String? birthDate;

  Patient({
    this.id,
    required this.firstName,
    required this.lastName,
    required this.identification,
    this.email = '',
    this.phone = const [],
    this.gender = '',
    this.birthDate,
  });

  factory Patient.fromJson(Map<String, dynamic> json) {
    return Patient(
      id: json['id'],
      firstName: json['first_name'] ?? '',
      lastName: json['last_name'] ?? '',
      identification: json['identification'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] != null
          ? List<String>.from((json['phone'] as List).map((e) => e.toString()))
          : [],
      gender: json['gender'] ?? '',
      birthDate: json['birth_date'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'first_name': firstName,
      'last_name': lastName,
      'identification': identification,
      'email': email,
      'phone': phone,
      'gender': gender,
      'birth_date': birthDate,
    };
  }

  Patient copyWith({
    int? id,
    String? firstName,
    String? lastName,
    String? identification,
    String? email,
    List<String>? phone,
    String? gender,
    String? birthDate,
  }) {
    return Patient(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      identification: identification ?? this.identification,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      gender: gender ?? this.gender,
      birthDate: birthDate ?? this.birthDate,
    );
  }

  DateTime? get birthDateAsDateTime {
    if (birthDate == null) return null;
    try {
      return DateTime.parse(birthDate!);
    } catch (e) {
      return null;
    }
  }
}
