import 'specialty.dart';
import 'room.dart';

class Profile {
  final String firstName;
  final String lastName;
  final String identification;
  final String email;
  final List<String> phone;
  final String? savedSignature;
  final List<Room>? rooms;
  final Specialty? specialty;

  Profile({
    this.firstName = '',
    this.lastName = '',
    this.identification = '',
    this.email = '',
    this.phone = const [],
    this.savedSignature,
    this.rooms,
    this.specialty,
  });

  bool get hasSavedSignature => savedSignature != null && savedSignature!.trim().isNotEmpty;

  factory Profile.fromJson(Map<String, dynamic> json) {
    return Profile(
      firstName: '${json['first_name'] ?? ''}',
      lastName: '${json['last_name'] ?? ''}',
      identification: '${json['identification'] ?? ''}',
      email: '${json['email'] ?? ''}',
      savedSignature: json['saved_signature'],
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
      if (savedSignature != null) 'saved_signature': savedSignature,
      if (specialty != null) 'specialty': specialty!.toJson(),
    };
  }

  Profile copyWith({
    String? firstName,
    String? lastName,
    String? identification,
    String? email,
    List<String>? phone,
    String? savedSignature,
    Specialty? specialty,
  }) {
    return Profile(
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      identification: identification ?? this.identification,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      savedSignature: savedSignature ?? this.savedSignature,
      specialty: specialty ?? this.specialty,
    );
  }

  String get fullName => '$firstName $lastName';
}
