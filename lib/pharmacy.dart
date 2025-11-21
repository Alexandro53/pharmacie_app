class Pharmacy {
  int? id;
  String name;
  String address;
  String phone;

  Pharmacy({
    this.id,
    required this.name,
    required this.address,
    required this.phone,
  });

  // Convertir en Map pour SQLite
  Map<String, dynamic> toMap() {
    return {'id': id, 'name': name, 'address': address, 'phone': phone};
  }

  // Créer depuis Map
  factory Pharmacy.fromMap(Map<String, dynamic> map) {
    return Pharmacy(
      id: map['id'],
      name: map['name'],
      address: map['address'],
      phone: map['phone'],
    );
  }
}
