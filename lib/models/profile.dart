import 'specialty.dart';
import 'room.dart';

class Profile {
  final String firstName;
  final String lastName;
  final String identification;
  final String email;
  final List<String> phone;
  final String? savedSignature;
  final DateTime? medicVerifiedAt;
  final bool isMedicVerified;
  final DateTime? certificateExpiresAt;
  final bool hasValidCertificate;
  final List<Room>? rooms;
  final Specialty? specialty;

  Profile({
    this.firstName = '',
    this.lastName = '',
    this.identification = '',
    this.email = '',
    this.phone = const [],
    this.savedSignature,
    this.medicVerifiedAt,
    bool? isMedicVerified,
    this.certificateExpiresAt,
    bool? hasValidCertificate,
    this.rooms,
    this.specialty,
  })  : isMedicVerified = isMedicVerified ?? (medicVerifiedAt != null),
        hasValidCertificate = hasValidCertificate ??
            (certificateExpiresAt != null && certificateExpiresAt.isAfter(DateTime.now()));

  bool get hasSavedSignature => savedSignature != null && savedSignature!.trim().isNotEmpty;

  factory Profile.fromJson(Map<String, dynamic> json) {
    final medicVerified = json['medic_verified_at'] != null
        ? DateTime.tryParse(json['medic_verified_at'].toString())
        : null;
    final certExpires = json['certificate_expires_at'] != null
        ? DateTime.tryParse(json['certificate_expires_at'].toString())
        : null;

    return Profile(
      firstName: '${json['first_name'] ?? ''}',
      lastName: '${json['last_name'] ?? ''}',
      identification: '${json['identification'] ?? ''}',
      email: '${json['email'] ?? ''}',
      savedSignature: json['saved_signature'],
      medicVerifiedAt: medicVerified,
      isMedicVerified: json['is_medic_verified'] as bool?,
      certificateExpiresAt: certExpires,
      hasValidCertificate: json['has_valid_certificate'] as bool?,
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
      if (medicVerifiedAt != null) 'medic_verified_at': medicVerifiedAt!.toIso8601String(),
      'is_medic_verified': isMedicVerified,
      if (certificateExpiresAt != null) 'certificate_expires_at': certificateExpiresAt!.toIso8601String(),
      'has_valid_certificate': hasValidCertificate,
      if (rooms != null) 'rooms': rooms!.map((r) => r.toJson()).toList(),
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
    bool clearSavedSignature = false,
    DateTime? medicVerifiedAt,
    bool? isMedicVerified,
    DateTime? certificateExpiresAt,
    bool? hasValidCertificate,
    List<Room>? rooms,
    Specialty? specialty,
  }) {
    return Profile(
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      identification: identification ?? this.identification,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      savedSignature: clearSavedSignature ? null : (savedSignature ?? this.savedSignature),
      medicVerifiedAt: medicVerifiedAt ?? this.medicVerifiedAt,
      isMedicVerified: isMedicVerified ?? this.isMedicVerified,
      certificateExpiresAt: certificateExpiresAt ?? this.certificateExpiresAt,
      hasValidCertificate: hasValidCertificate ?? this.hasValidCertificate,
      rooms: rooms ?? this.rooms,
      specialty: specialty ?? this.specialty,
    );
  }

  String get fullName => '$firstName $lastName';
}
