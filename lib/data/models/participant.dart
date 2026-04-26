class Participant {
  final String id;
  final String name;
  final int seed; // Seeding position (1-based)

  const Participant({
    required this.id,
    required this.name,
    required this.seed,
  });

  factory Participant.fromJson(Map<String, dynamic> json) {
    return Participant(
      id: json['id'] as String,
      name: json['name'] as String,
      seed: json['seed'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'seed': seed,
    };
  }

  Participant copyWith({
    String? id,
    String? name,
    int? seed,
  }) {
    return Participant(
      id: id ?? this.id,
      name: name ?? this.name,
      seed: seed ?? this.seed,
    );
  }

  @override
  String toString() => 'Participant(id: $id, name: $name, seed: $seed)';
}
