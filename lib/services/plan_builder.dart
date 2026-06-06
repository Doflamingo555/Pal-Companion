import '../models/breeding_plan.dart';
import '../models/solver_result.dart';

class PlanBuilder {
  static BreedingPlan fromSolver({
    required String targetId,
    required String planName,
    required TreeNode solverNode,
  }) {
    final breedNodes = <BreedNode>[];
    _collectSteps(solverNode, breedNodes);

    final steps = <PlanStep>[];

    for (var i = 0; i < breedNodes.length; i++) {
      final node = breedNodes[i];

      steps.add(
        PlanStep(
          index: i + 1,
          leftId: node.left.pal,
          rightId: node.right.pal,
          resultId: node.pal,
        ),
      );
    }

    return BreedingPlan(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: planName,
      targetId: targetId,
      steps: steps,
    );
  }

  static void _collectSteps(
      TreeNode node,
      List<BreedNode> steps,
      ) {
    if (node is! BreedNode) {
      return;
    }

    _collectSteps(node.left, steps);
    _collectSteps(node.right, steps);

    steps.add(node);
  }
}