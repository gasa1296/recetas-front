class Room {
  final int? id;
  final String name;
  final String identification;
  final String zip;
  final String address;
  final List<String> phone;

  Room({
    this.id,
    required this.name,
    required this.identification,
    this.zip = '',
    this.address = '',
    this.phone = const [],
  });

  factory Room.fromJson(Map<String, dynamic> json) {
    return Room(
      id: json['id'],
      name: '${json['name'] ?? ''}',
      identification: '${json['identification'] ?? ''}',
      zip: '${json['zip'] ?? ''}',
      address: '${json['address'] ?? ''}',
      phone: json['phone'] != null
          ? List<String>.from((json['phone'] as List).map((e) => e.toString()))
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'identification': identification,
      'zip': zip,
      'address': address,
      'phone': phone,
    };
  }

  Room copyWith({
    int? id,
    String? name,
    String? identification,
    String? zip,
    String? address,
    List<String>? phone,
  }) {
    return Room(
      id: id ?? this.id,
      name: name ?? this.name,
      identification: identification ?? this.identification,
      zip: zip ?? this.zip,
      address: address ?? this.address,
      phone: phone ?? this.phone,
    );
  }
}
