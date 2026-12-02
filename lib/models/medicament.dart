class Medicament {
  final int id;
  final String activeIngredient;
  final String concentration;
  final String type;
  final String group;
  final String? sanitaryRegistration;
  final String? presentation;
  final bool isControlledSubstance;

  Medicament({
    required this.id,
    required this.activeIngredient,
    required this.concentration,
    required this.type,
    required this.group,
    this.sanitaryRegistration,
    this.presentation,
    this.isControlledSubstance = false,
  });

  factory Medicament.fromJson(Map<String, dynamic> json) {
    return Medicament(
      id: json['id'] ?? 0,
      activeIngredient: json['active_ingredient'] ?? '',
      concentration: json['concentration'] ?? '',
      type: json['type'] ?? '',
      group: json['group'] ?? '',
      sanitaryRegistration: json['sanitary_registration']?.toString(),
      presentation: json['presentation']?.toString(),
      isControlledSubstance: json['is_controlled_substance'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'active_ingredient': activeIngredient,
      'concentration': concentration,
      'type': type,
      'group': group,
      if (sanitaryRegistration != null)
        'sanitary_registration': sanitaryRegistration,
      if (presentation != null) 'presentation': presentation,
      'is_controlled_substance': isControlledSubstance,
    };
  }
}

class PrescriptionMedicament extends Medicament {
  final String dosage;
  final String frequency;
  final String duration;
  final int? medicamentQuantity;
  final int dispensedQuantity;
  final int? remainingQuantity;
  final String? recommendedBrand;

  PrescriptionMedicament({
    required super.id,
    required super.activeIngredient,
    required super.concentration,
    required super.type,
    required super.group,
    super.sanitaryRegistration,
    super.presentation,
    super.isControlledSubstance = false,
    this.dosage = '',
    this.frequency = '',
    this.duration = '',
    this.medicamentQuantity,
    this.dispensedQuantity = 0,
    this.remainingQuantity,
    this.recommendedBrand,
  });

  factory PrescriptionMedicament.fromJson(Map<String, dynamic> json) {
    return PrescriptionMedicament(
      id: json['id'] ?? 0,
      activeIngredient: json['active_ingredient'] ?? '',
      concentration: json['concentration'] ?? '',
      type: json['type'] ?? '',
      group: json['group'] ?? '',
      sanitaryRegistration: json['sanitary_registration']?.toString(),
      presentation: json['presentation']?.toString(),
      isControlledSubstance: json['is_controlled_substance'] == true,
      dosage: json['dosage'] ?? '',
      frequency: json['frequency'] ?? '',
      duration: json['duration'] ?? '',
      medicamentQuantity: json['medicament_quantity'] != null
          ? int.tryParse(json['medicament_quantity'].toString())
          : null,
      dispensedQuantity: json['dispensed_quantity'] != null
          ? (int.tryParse(json['dispensed_quantity'].toString()) ?? 0)
          : 0,
      remainingQuantity: json['remaining_quantity'] != null
          ? int.tryParse(json['remaining_quantity'].toString())
          : null,
      recommendedBrand: json['recommended_brand'],
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      ...super.toJson(),
      'dosage': dosage,
      'frequency': frequency,
      'duration': duration,
      'medicament_quantity': medicamentQuantity,
      'recommended_brand': recommendedBrand,
    };
  }

  PrescriptionMedicament copyWith({
    int? id,
    String? activeIngredient,
    String? concentration,
    String? type,
    String? group,
    String? sanitaryRegistration,
    String? presentation,
    bool? isControlledSubstance,
    String? dosage,
    String? frequency,
    String? duration,
    int? medicamentQuantity,
    int? dispensedQuantity,
    int? remainingQuantity,
    String? recommendedBrand,
  }) {
    return PrescriptionMedicament(
      id: id ?? this.id,
      activeIngredient: activeIngredient ?? this.activeIngredient,
      concentration: concentration ?? this.concentration,
      type: type ?? this.type,
      group: group ?? this.group,
      sanitaryRegistration: sanitaryRegistration ?? this.sanitaryRegistration,
      presentation: presentation ?? this.presentation,
      isControlledSubstance:
          isControlledSubstance ?? this.isControlledSubstance,
      dosage: dosage ?? this.dosage,
      frequency: frequency ?? this.frequency,
      duration: duration ?? this.duration,
      medicamentQuantity: medicamentQuantity ?? this.medicamentQuantity,
      dispensedQuantity: dispensedQuantity ?? this.dispensedQuantity,
      remainingQuantity: remainingQuantity ?? this.remainingQuantity,
      recommendedBrand: recommendedBrand ?? this.recommendedBrand,
    );
  }
}
