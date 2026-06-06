import 'dart:convert';

class BreedingPlan {
  BreedingPlan({
    required this.id,
    required this.name,
    required this.targetId,
    required this.steps,
  });

  final String id;
  String name;
  final String targetId;
  final List<PlanStep> steps;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'targetId': targetId,
        'steps': steps.map((e) => e.toJson()).toList(),
      };

  factory BreedingPlan.fromJson(Map<String, dynamic> json) {
    return BreedingPlan(
      id: json['id'],
      name: json['name'],
      targetId: json['targetId'],
      steps: (json['steps'] as List)
          .map((e) => PlanStep.fromJson(e))
          .toList(),
    );
  }

  String encode() => jsonEncode(toJson());

  int get completedSteps =>
      steps.where((e) => e.completed).length;
  double get progress {
    if (steps.isEmpty) return 0;

    return completedSteps / steps.length;
  }
  bool isUnlocked(int index) {
    if (index == 0) return true;

    return steps[index - 1].completed;
  }
}

class PlanStep {
  PlanStep({
    required this.index,
    required this.leftId,
    required this.rightId,
    required this.resultId,
    this.completed = false,
  });

  final int index;
  final String leftId;
  final String rightId;
  final String resultId;

  bool completed;

  Map<String, dynamic> toJson() => {
    'index': index,
    'leftId': leftId,
    'rightId': rightId,
    'resultId': resultId,
    'completed': completed,
  };

  factory PlanStep.fromJson(Map<String, dynamic> json) {
    return PlanStep(
      index: json['index'],
      leftId: json['leftId'],
      rightId: json['rightId'],
      resultId: json['resultId'],
      completed: json['completed'] ?? false,
    );
  }
}

