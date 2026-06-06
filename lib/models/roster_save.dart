class RosterSave {
  RosterSave({
    required this.targetId,
    required this.owned,
    required this.required,
    required this.optional,
  });

  final String? targetId;
  final List<String> owned;
  final List<String> required;
  final List<String> optional;

  Map<String, dynamic> toJson() => {
    'targetId': targetId,
    'owned': owned,
    'required': required,
    'optional': optional,
  };

  factory RosterSave.fromJson(Map<String, dynamic> json) {
    return RosterSave(
      targetId: json['targetId'],
      owned: List<String>.from(json['owned'] ?? []),
      required: List<String>.from(json['required'] ?? []),
      optional: List<String>.from(json['optional'] ?? []),
    );
  }
}