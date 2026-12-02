class Contact {
  const Contact({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.company,
    required this.city,
    required this.notes,
  });

  final String id;
  final String name;
  final String email;
  final String phone;
  final String company;
  final String city;
  final String notes;

  factory Contact.fromJson(Map<String, dynamic> json) => Contact(
    id: json['id'].toString(),
    name: json['name'] as String,
    email: json['email'] as String,
    phone: json['phone'] as String,
    company: json['company'] as String,
    city: json['city'] as String,
    notes: json['notes'] as String? ?? '',
  );

  Map<String, dynamic> toJson() => {
    if (id.isNotEmpty) 'id': id,
    'name': name,
    'email': email,
    'phone': phone,
    'company': company,
    'city': city,
    'notes': notes,
  };

  Contact copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? company,
    String? city,
    String? notes,
  }) => Contact(
    id: id ?? this.id,
    name: name ?? this.name,
    email: email ?? this.email,
    phone: phone ?? this.phone,
    company: company ?? this.company,
    city: city ?? this.city,
    notes: notes ?? this.notes,
  );
}
