class Medicament {
  final int id;
  final String activeIngredient;
  final String concentration;
  final String type;
  final String group;

  Medicament({
    required this.id,
    required this.activeIngredient,
    required this.concentration,
    required this.type,
    required this.group,
  });

  factory Medicament.fromJson(Map<String, dynamic> json) {
    return Medicament(
      id: json['id'] ?? 0,
      activeIngredient: json['active_ingredient'] ?? '',
      concentration: json['concentration'] ?? '',
      type: json['type'] ?? '',
      group: json['group'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'active_ingredient': activeIngredient,
      'concentration': concentration,
      'type': type,
      'group': group,
    };
  }
}

class PrescriptionMedicament extends Medicament {
  final String dosage;
  final String frequency;
  final String duration;
  final int? medicamentQuantity;
  final String? recommendedBrand;

  PrescriptionMedicament({
    required super.id,
    required super.activeIngredient,
    required super.concentration,
    required super.type,
    required super.group,
    this.dosage = '',
    this.frequency = '',
    this.duration = '',
    this.medicamentQuantity,
    this.recommendedBrand,
  });

  factory PrescriptionMedicament.fromJson(Map<String, dynamic> json) {
    return PrescriptionMedicament(
      id: json['id'] ?? 0,
      activeIngredient: json['active_ingredient'] ?? '',
      concentration: json['concentration'] ?? '',
      type: json['type'] ?? '',
      group: json['group'] ?? '',
      dosage: json['dosage'] ?? '',
      frequency: json['frequency'] ?? '',
      duration: json['duration'] ?? '',
      medicamentQuantity: json['medicament_quantity'] != null ? int.tryParse(json['medicament_quantity'].toString()) : null,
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
    String? dosage,
    String? frequency,
    String? duration,
    int? medicamentQuantity,
    String? recommendedBrand,
  }) {
    return PrescriptionMedicament(
      id: id ?? this.id,
      activeIngredient: activeIngredient ?? this.activeIngredient,
      concentration: concentration ?? this.concentration,
      type: type ?? this.type,
      group: group ?? this.group,
      dosage: dosage ?? this.dosage,
      frequency: frequency ?? this.frequency,
      duration: duration ?? this.duration,
      medicamentQuantity: medicamentQuantity ?? this.medicamentQuantity,
      recommendedBrand: recommendedBrand ?? this.recommendedBrand,
    );
  }
}
