import 'package:flutter/material.dart';

import '../models/pal.dart';
import '../models/pal_data.dart';
import '../models/solver_result.dart';
import '../utils/string_utils.dart';

class PathFinderScreen extends StatelessWidget {
  const PathFinderScreen({
    super.key,
    required this.loaded,
    required this.targetController,
    required this.ownedController,
    required this.requiredController,
    required this.optionalController,
    required this.owned,
    required this.required,
    required this.optional,
    required this.ownedVersion,
    required this.requiredVersion,
    required this.optionalVersion,
    required this.maxDepth,
    required this.solving,
    required this.status,
    required this.result,
    required this.onSolve,
    required this.onSavePlan,
    required this.onAddOwned,
    required this.onAddRequired,
    required this.onAddOptional,
    required this.onPickOwned,
    required this.onPickRequired,
    required this.onPickOptional,
    required this.onRemoveOwned,
    required this.onRemoveRequired,
    required this.onRemoveOptional,
    required this.onDepthChanged,
    required this.onTargetSelected,
  });

  final PalData loaded;
  final TextEditingController targetController;
  final TextEditingController ownedController;
  final TextEditingController requiredController;
  final TextEditingController optionalController;

  final Set<String> owned;
  final Set<String> required;
  final Set<String> optional;

  final int ownedVersion;
  final int requiredVersion;
  final int optionalVersion;
  final int maxDepth;

  final bool solving;
  final String status;
  final SolverResult? result;

  final VoidCallback onSolve;
  final VoidCallback onSavePlan;
  final VoidCallback onAddOwned;
  final VoidCallback onAddRequired;
  final VoidCallback onAddOptional;

  final ValueChanged<Pal> onPickOwned;
  final ValueChanged<Pal> onPickRequired;
  final ValueChanged<Pal> onPickOptional;

  final ValueChanged<String> onRemoveOwned;
  final ValueChanged<String> onRemoveRequired;
  final ValueChanged<String> onRemoveOptional;

  final ValueChanged<int> onDepthChanged;
  final ValueChanged<Pal> onTargetSelected;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: Text(
          'Generated skeleton PathFinderScreen.\nMove the existing UI from main.dart into this file.',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}




