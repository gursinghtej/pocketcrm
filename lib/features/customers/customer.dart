class Customer {
  final String id;
  final String name;
  final String phone;
  final String business;
  final String email;

  const Customer({
    required this.id,
    required this.name,
    required this.phone,
    required this.business,
    required this.email,
  });

  Customer copyWith({
    String? name,
    String? phone,
    String? business,
    String? email,
  }) {
    return Customer(
      id: id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      business: business ?? this.business,
      email: email ?? this.email,
    );
  }
}