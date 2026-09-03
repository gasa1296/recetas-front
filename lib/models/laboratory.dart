class Brand {
  final int id;
  final int laboratoryId;
  final String name;
  final bool isActive;

  const Brand({
    required this.id,
    required this.laboratoryId,
    required this.name,
    required this.isActive,
  });

  factory Brand.fromJson(Map<String, dynamic> json) {
    return Brand(
      id: (json['id'] as num?)?.toInt() ?? 0,
      laboratoryId: (json['laboratory_id'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? '',
      isActive: json['is_active'] as bool? ?? true,
    );
  }
}

class Laboratory {
  final int id;
  final String name;
  final String? code;
  final String? country;
  final bool isActive;
  final List<Brand> brands;

  const Laboratory({
    required this.id,
    required this.name,
    this.code,
    this.country,
    required this.isActive,
    required this.brands,
  });

  factory Laboratory.fromJson(Map<String, dynamic> json) {
    return Laboratory(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? '',
      code: json['code'] as String?,
      country: json['country'] as String?,
      isActive: json['is_active'] as bool? ?? true,
      brands: (json['brands'] as List<dynamic>?)
              ?.map((b) => Brand.fromJson(b as Map<String, dynamic>))
              .toList() ??
          const [],
    );
  }
}
