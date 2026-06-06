import 'package:flutter/material.dart';

import '../models/breeding_plan.dart';
import '../models/pal_data.dart';
import 'path_finder_widgets.dart';

class PlansScreen extends StatelessWidget {
  const PlansScreen({
    super.key,
    required this.plans,
    required this.data,
    required this.onToggleStep,
    required this.onDeletePlan,
    required this.onRenamePlan,
  });

  final List<BreedingPlan> plans;
  final PalData data;

  final void Function(
      BreedingPlan plan,
      int stepIndex,
      ) onToggleStep;

  final void Function(
      BreedingPlan plan,
      ) onDeletePlan;

  final void Function(
      BreedingPlan plan,
      ) onRenamePlan;
  @override
  Widget build(BuildContext context) {
    if (plans.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.assignment_outlined,
              size: 64,
            ),
            SizedBox(height: 16),
            Text(
              'No saved plans yet.',
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: plans.length,
      itemBuilder: (context, index) {
        final plan = plans[index];
        final targetId =
        plan.steps.isNotEmpty
            ? plan.steps.last.resultId
            : null;

        final targetPal =
        targetId == null
            ? null
            : data.byId[targetId];

        return Card(
          elevation: 2,
          margin: const EdgeInsets.only(bottom: 16),
          child: ExpansionTile(
            title: Row(
              children: [
                if (targetPal != null)
                  CircleAvatar(
                    radius: 16,
                    backgroundImage: AssetImage(
                      'assets/icons/${targetPal.id}.png',
                    ),
                  ),

                const SizedBox(width: 10),

                Expanded(
                  child: Text(
                    plan.name,
                  ),
                ),
              ],
            ),
            subtitle: Text(
              '${(plan.progress * 100).round()}% complete • '
                  '${plan.completedSteps}/${plan.steps.length} steps',
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () {
                    onRenamePlan(plan);
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () {
                    onDeletePlan(plan);
                  },
                ),
              ],
            ),
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    minHeight: 10,
                    value: plan.progress,
                  ),
                ),
              ),
              const SizedBox(height: 12),

              for (var i = 0; i < plan.steps.length; i++)
                _StepTile(
                  step: plan.steps[i],
                  unlocked: plan.isUnlocked(i),
                  data: data,
                  onChanged: () {
                    onToggleStep(plan, i);
                  },
                ),

              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }
}

class _StepTile extends StatelessWidget {
  const _StepTile({
    required this.step,
    required this.unlocked,
    required this.data,
    required this.onChanged,
  });

  final PlanStep step;
  final bool unlocked;
  final PalData data;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final left =
        data.byId[step.leftId]?.name ?? step.leftId;

    final right =
        data.byId[step.rightId]?.name ?? step.rightId;

    final result =
        data.byId[step.resultId]?.name ?? step.resultId;
    final leftPal = data.byId[step.leftId];
    final rightPal = data.byId[step.rightId];
    final resultPal = data.byId[step.resultId];

    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 4,
      ),
      child: CheckboxListTile(
        value: step.completed,
        enabled: unlocked,
        onChanged: (_) => onChanged(),
        title: Text(
          'Step ${step.index}',
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Row(
            children: [
              if (leftPal != null)
                PalAvatar(
                  pal: leftPal,
                  radius: 14,
                ),

              const SizedBox(width: 6),

              Expanded(
                child: Text(
                  left,
                  overflow: TextOverflow.ellipsis,
                ),
              ),

              const Text(' + '),

              if (rightPal != null)
                PalAvatar(
                  pal: rightPal,
                  radius: 14,
                ),

              const SizedBox(width: 6),

              Expanded(
                child: Text(
                  right,
                  overflow: TextOverflow.ellipsis,
                ),
              ),

              const Text(' = '),

              if (resultPal != null)
                PalAvatar(
                  pal: resultPal,
                  radius: 14,
                ),

              const SizedBox(width: 6),

              Expanded(
                child: Text(
                  result,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        secondary: Icon(
          step.completed
              ? Icons.task_alt
              : unlocked
              ? Icons.play_circle_outline
              : Icons.lock,
        ),
      ),
    );
  }
}