import 'specialty.dart';
import 'room.dart';

class Profile {
  final String firstName;
  final String lastName;
  final String identification;
  final String email;
  final List<String> phone;
  final List<Room>? rooms;
  final Specialty? specialty;

  Profile({
    this.firstName = '',
    this.lastName = '',
    this.identification = '',
    this.email = '',
    this.phone = const [],
    this.rooms,
    this.specialty,
  });

  factory Profile.fromJson(Map<String, dynamic> json) {
    return Profile(
      firstName: '${json['first_name'] ?? ''}',
      lastName: '${json['last_name'] ?? ''}',
      identification: '${json['identification'] ?? ''}',
      email: '${json['email'] ?? ''}',
      phone: json['phone'] != null
          ? List<String>.from((json['phone'] as List).map((e) => e.toString()))
          : [],
      rooms: json['rooms'] != null
          ? (json['rooms'] as List).map((r) => Room.fromJson(r)).toList()
          : null,
      specialty: json['specialty'] != null
          ? Specialty.fromJson(json['specialty'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'first_name': firstName,
      'last_name': lastName,
      'identification': identification,
      'email': email,
      'phone': phone,
      if (specialty != null) 'specialty': specialty!.toJson(),
    };
  }

  Profile copyWith({
    String? firstName,
    String? lastName,
    String? identification,
    String? email,
    List<String>? phone,
    Specialty? specialty,
  }) {
    return Profile(
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      identification: identification ?? this.identification,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      specialty: specialty ?? this.specialty,
    );
  }

  String get fullName => '$firstName $lastName';
}
