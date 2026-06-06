class Pal {
  Pal({required this.id, required this.name, required this.rank, required this.icon});

  factory Pal.fromJson(Map<String, dynamic> json) {
    return Pal(
      id: json['id'] as String,
      name: json['name'] as String,
      rank: json['rank'] as int,
      icon: json['icon'] as String? ?? '',
    );
  }

  final String id;
  final String name;
  final int rank;
  final String icon;
}