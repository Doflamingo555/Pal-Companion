import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../models/pal.dart';
import '../models/pal_data.dart';
import '../models/solver_result.dart';
import '../utils/string_utils.dart';

class PalField extends StatelessWidget {
  const PalField({
    required this.label,
    required this.controller,
    required this.pals,
    required this.onSubmitted,
    this.onSelected,
    this.excludedIds,
    super.key,
  });

  final String label;
  final TextEditingController controller;
  final List<Pal> pals;
  final Set<String>? excludedIds;
  final ValueChanged<String> onSubmitted;
  final ValueChanged<Pal>? onSelected;

  @override
  Widget build(BuildContext context) {
    return Autocomplete<Pal>(
      displayStringForOption: (pal) => pal.name,
      optionsBuilder: (value) {
        final query = normalize(value.text);
        if (query.isEmpty) return const Iterable<Pal>.empty();
        return pals.where((pal) {
          final matchesSearch =
          normalize(pal.name).contains(query);

          final notExcluded =
          !(excludedIds?.contains(pal.id) ?? false);

          return matchesSearch && notExcluded;
        }).take(20);
      },
      optionsViewBuilder: (
          context,
          onSelected,
          options,
          ) {
        return Align(
          alignment: Alignment.topLeft,
          child: Material(
            elevation: 4,
            child: SizedBox(
              width: 350,
              child: ListView.builder(
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                itemCount: options.length,
                itemBuilder: (context, index) {
                  final pal =
                  options.elementAt(index);

                  return ListTile(
                    leading: PalAvatar(
                      pal: pal,
                      radius: 16,
                    ),
                    title: Text(
                      pal.name,
                    ),
                    onTap: () {
                      onSelected(pal);
                    },
                  );
                },
              ),
            ),
          ),
        );
      },
      onSelected: (pal) {
        controller.text = pal.name;
        onSelected?.call(pal);
      },
      fieldViewBuilder: (context, textController, focusNode, onSubmit) {
        if (textController.text != controller.text) textController.text = controller.text;
        textController.addListener(() => controller.text = textController.text);
        return TextField(
          controller: textController,
          focusNode: focusNode,
          decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
          textInputAction: TextInputAction.done,
          onSubmitted: onSubmitted,
        );
      },
    );
  }




}

class ChipEditor extends StatelessWidget {
  const ChipEditor({
    required this.label,
    required this.controller,
    required this.pals,
    required this.ids,
    required this.byId,
    required this.onAdd,
    required this.onPick,
    required this.onRemove,
    required this.version,
    super.key,
  });

  final String label;
  final TextEditingController controller;
  final List<Pal> pals;
  final Set<String> ids;
  final Map<String, Pal> byId;
  final VoidCallback onAdd;
  final ValueChanged<Pal> onPick;
  final ValueChanged<String> onRemove;
  final int version;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: PalField(
                key: ValueKey('$label-$version'),
                label: label,
                controller: controller,
                pals: pals,
                excludedIds: ids,
                onSelected: onPick,
                onSubmitted: (_) => onAdd(),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filledTonal(
              tooltip: 'Add',
              onPressed: onAdd,
              icon: const Icon(Icons.add),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: ids
              .map((id) => byId[id])
              .whereType<Pal>()
              .map((pal) => InputChip(
            avatar: PalAvatar(pal: pal, radius: 14),
            label: Text(pal.name),
            onDeleted: () => onRemove(pal.id),
          ))
              .toList(),
        ),
      ],
    );
  }
}

class ResultView extends StatelessWidget {
  const ResultView({required this.result, required this.data, required this.maxDepth, super.key});

  final SolverResult? result;
  final PalData data;
  final int maxDepth;

  @override
  Widget build(BuildContext context) {
    final found = result;
    if (found == null) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(18),
          child: Text('Select a target and add owned pals.'),
        ),
      );
    }
    final steps = <BreedNode>[];
    collectSteps(found.node, steps);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            Metric(label: 'Breeds', value: '${found.cost}'),
            Metric(label: 'Levels', value: '${found.depth}/$maxDepth'),
            Metric(label: 'Target', value: data.byId[found.id]?.name ?? found.id),
          ],
        ),
        const SizedBox(height: 12),
        for (var index = 0; index < steps.length; index++)
          StepCard(index: index + 1, node: steps[index], data: data),
      ],
    );
  }
}

class Metric extends StatelessWidget {
  const Metric({required this.label, required this.value, super.key});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Chip(label: Text('$label: $value'));
  }
}

class StepCard extends StatelessWidget {
  const StepCard({required this.index, required this.node, required this.data, super.key});

  final int index;
  final BreedNode node;
  final PalData data;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Step $index', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: PalTile(pal: data.byId[node.left.pal])),
                const Padding(padding: EdgeInsets.symmetric(horizontal: 6), child: Text('+')),
                Expanded(child: PalTile(pal: data.byId[node.right.pal])),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Padding(padding: EdgeInsets.only(right: 8), child: Text('=')),
                Expanded(child: PalTile(pal: data.byId[node.pal])),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class PalTile extends StatelessWidget {
  const PalTile({required this.pal, super.key});

  final Pal? pal;

  @override
  Widget build(BuildContext context) {
    final value = pal;
    if (value == null) return const Text('Unknown');
    return Row(
      children: [
        PalAvatar(pal: value, radius: 16),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value.name, overflow: TextOverflow.ellipsis),
              Text('Rank ${value.rank}', style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ],
    );
  }
}

class PalAvatar extends StatelessWidget {
  const PalAvatar({required this.pal, required this.radius, super.key});

  final Pal pal;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final fallback = CircleAvatar(
      radius: radius,
      child: Icon(
        Icons.catching_pokemon,
        size: radius,
      ),
    );

    return CircleAvatar(
      radius: radius,
      backgroundColor:
      Theme.of(context)
          .colorScheme
          .surfaceContainerHighest,
      child: ClipOval(
        child: Image.asset(
          'assets/icons/${pal.id}.png',
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) {
            return fallback;
          },
        ),
      ),
    );
  }
}

void collectSteps(TreeNode node, List<BreedNode> steps) {
  if (node is! BreedNode) return;
  collectSteps(node.left, steps);
  collectSteps(node.right, steps);
  steps.add(node);
}