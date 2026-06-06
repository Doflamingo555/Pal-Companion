class SolverResult {
  SolverResult({
    required this.id,
    required this.cost,
    required this.depth,
    required this.requiredMask,
    required this.optionalMask,
    required this.node,
  });

  final String id;
  final int cost;
  final int depth;
  final int requiredMask;
  final int optionalMask;
  final TreeNode node;
}
abstract class TreeNode {
  TreeNode(this.pal);
  final String pal;
}

class OwnedNode extends TreeNode {
  OwnedNode(super.pal);
}

class BreedNode extends TreeNode {
  BreedNode({required String pal, required this.left, required this.right}) : super(pal);

  final TreeNode left;
  final TreeNode right;
}