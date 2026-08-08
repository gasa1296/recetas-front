class User {
  final int? id;
  final String firstName;
  final String lastName;
  final String name;
  final String identification;
  final String email;
  final List<String> phone;

  User({
    this.id,
    this.firstName = '',
    this.lastName = '',
    this.name = '',
    this.identification = '',
    this.email = '',
    this.phone = const [],
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      firstName: json['first_name'] ?? '',
      lastName: json['last_name'] ?? '',
      name: json['name'] ?? '',
      identification: json['identification'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] != null
          ? List<String>.from(json['phone'])
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'first_name': firstName,
      'last_name': lastName,
      'name': name,
      'identification': identification,
      'email': email,
      'phone': phone,
    };
  }

  String get fullName => name.isNotEmpty ? name : '$firstName $lastName';
}
