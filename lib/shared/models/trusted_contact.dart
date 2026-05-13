class TrustedContact {
  final String id;
  final String name;
  final String phone;
  final String? photoUrl;
  final int priority;

  const TrustedContact({
    required this.id,
    required this.name,
    required this.phone,
    this.photoUrl,
    required this.priority,
  });

  TrustedContact copyWith({
    String? id,
    String? name,
    String? phone,
    String? photoUrl,
    int? priority,
  }) {
    return TrustedContact(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      photoUrl: photoUrl ?? this.photoUrl,
      priority: priority ?? this.priority,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'photoUrl': photoUrl,
      'priority': priority,
    };
  }

  factory TrustedContact.fromMap(Map<String, dynamic> map) {
    return TrustedContact(
      id: map['id'] as String,
      name: map['name'] as String,
      phone: map['phone'] as String,
      photoUrl: map['photoUrl'] as String?,
      priority: map['priority'] as int,
    );
  }

  // Alias for SharedPreferences JSON serialisation
  Map<String, dynamic> toJson() => toMap();
  factory TrustedContact.fromJson(Map<String, dynamic> json) =>
      TrustedContact.fromMap(json);

  @override
  String toString() => 'TrustedContact($name, $phone, priority: $priority)';
}
