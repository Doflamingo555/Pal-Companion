class BreedingEdge {
  BreedingEdge({required this.parentA, required this.parentB, required this.child});

  factory BreedingEdge.fromJson(Map<String, dynamic> json) {
    return BreedingEdge(
      parentA: json['a'] as String,
      parentB: json['b'] as String,
      child: json['child'] as String,
    );
  }

  final String parentA;
  final String parentB;
  final String child;
}
