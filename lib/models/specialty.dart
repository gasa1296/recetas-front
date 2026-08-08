class SpecialtyIdentification {
  final String medicSociety;
  final String medicRegistration;

  SpecialtyIdentification({
    this.medicSociety = '',
    this.medicRegistration = '',
  });

  factory SpecialtyIdentification.fromJson(Map<String, dynamic> json) {
    return SpecialtyIdentification(
      medicSociety: '${json['medic_society'] ?? ''}',
      medicRegistration: '${json['medic_registration'] ?? ''}',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'medic_society': medicSociety,
      'medic_registration': medicRegistration,
    };
  }
}

class Specialty {
  final int? id;
  final String name;
  final SpecialtyIdentification identification;

  Specialty({
    this.id,
    this.name = '',
    SpecialtyIdentification? identification,
  }) : identification = identification ?? SpecialtyIdentification();

  factory Specialty.fromJson(Map<String, dynamic> json) {
    return Specialty(
      id: json['id'],
      name: '${json['name'] ?? ''}',
      identification: json['identification'] != null
          ? SpecialtyIdentification.fromJson(json['identification'])
          : SpecialtyIdentification(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'identification': identification.toJson(),
    };
  }
}
