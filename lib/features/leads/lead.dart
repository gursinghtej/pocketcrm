class Lead {
  final String id;
  final String name;
  final String phone;
  final String business;
  final String email;
  final String source;
  final String status;
  final DateTime? followUpDate;
  final String? followUpNote;
  final DateTime createdAt;

  const Lead({
    required this.id,
    required this.name,
    required this.phone,
    required this.business,
    required this.email,
    required this.source,
    required this.status,
    this.followUpDate,
    this.followUpNote,
    required this.createdAt,
  });

  Lead copyWith({
    String? name,
    String? phone,
    String? business,
    String? email,
    String? source,
    String? status,
    DateTime? followUpDate,
    String? followUpNote,
  }) {
    return Lead(
      id: id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      business: business ?? this.business,
      email: email ?? this.email,
      source: source ?? this.source,
      status: status ?? this.status,
      followUpDate: followUpDate ?? this.followUpDate,
      followUpNote: followUpNote ?? this.followUpNote,
      createdAt: createdAt,
    );
  }
}
