import 'package:flutter/material.dart';
import 'package:palworld_breeding_path/screens/path_finder_widgets.dart';

import '../models/pal.dart';
import '../models/pal_data.dart';

class BreedingCalculatorScreen extends StatefulWidget {
  const BreedingCalculatorScreen({
    super.key,
    required this.data,
  });

  final PalData data;

  @override
  State<BreedingCalculatorScreen> createState() =>
      _BreedingCalculatorScreenState();
}

class _BreedingCalculatorScreenState
    extends State<BreedingCalculatorScreen> {
  int mode = 0;

  final parentAController = TextEditingController();
  final parentBController = TextEditingController();
  final childController = TextEditingController();

  String? parentAId;
  String? parentBId;
  String? childId;

  @override
  void dispose() {
    parentAController.dispose();
    parentBController.dispose();
    childController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SegmentedButton<int>(
          segments: const [
            ButtonSegment(
              value: 0,
              label: Text('Parents → Child'),
              icon: Icon(Icons.arrow_forward),
            ),
            ButtonSegment(
              value: 1,
              label: Text('Child → Parents'),
              icon: Icon(Icons.arrow_back),
            ),
          ],
          selected: {mode},
          onSelectionChanged: (value) {
            setState(() {
              mode = value.first;
            });
          },
        ),
        const SizedBox(height: 20),
        if (mode == 0)
          _ParentsToChildView(
            data: data,
            parentAController: parentAController,
            parentBController: parentBController,
            parentAId: parentAId,
            parentBId: parentBId,
            onParentASelected: (id) {
              setState(() {
                parentAId = id;
              });
            },
            onParentBSelected: (id) {
              setState(() {
                parentBId = id;
              });
            },
          ),
        if (mode == 1)
          _ChildToParentsView(
            data: data,
            childController: childController,
            childId: childId,
            onChildSelected: (id) {
              setState(() {
                childId = id;
              });
            },
          ),
      ],
    );
  }
}

class _ParentsToChildView extends StatelessWidget {
  const _ParentsToChildView({
    required this.data,
    required this.parentAController,
    required this.parentBController,
    required this.parentAId,
    required this.parentBId,
    required this.onParentASelected,
    required this.onParentBSelected,
  });

  final PalData data;
  final TextEditingController parentAController;
  final TextEditingController parentBController;
  final String? parentAId;
  final String? parentBId;
  final ValueChanged<String> onParentASelected;
  final ValueChanged<String> onParentBSelected;

  @override
  Widget build(BuildContext context) {
    final match = parentAId == null || parentBId == null
        ? null
        : data.breeding.where((edge) {
      return (edge.parentA == parentAId &&
          edge.parentB == parentBId) ||
          (edge.parentA == parentBId &&
              edge.parentB == parentAId);
    }).cast<dynamic?>().firstOrNull;

    final child = match == null ? null : data.byId[match.child];

    return Column(
      children: [
        _PalAutocomplete(
          label: 'Parent A',
          controller: parentAController,
          pals: data.pals,
          onSelected: (pal) => onParentASelected(pal.id),
        ),
        const SizedBox(height: 12),
        _PalAutocomplete(
          label: 'Parent B',
          controller: parentBController,
          pals: data.pals,
          onSelected: (pal) => onParentBSelected(pal.id),
        ),
        const SizedBox(height: 24),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: child == null
                ? const Text('Select two parents')
                : Column(
              children: [
                const Text(
                  'Child',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                PalAvatar(
                  pal: child,
                  radius: 40,
                ),
                const SizedBox(height: 12),
                Text(
                  child.name,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ChildToParentsView extends StatelessWidget {
  const _ChildToParentsView({
    required this.data,
    required this.childController,
    required this.childId,
    required this.onChildSelected,
  });

  final PalData data;
  final TextEditingController childController;
  final String? childId;
  final ValueChanged<String> onChildSelected;

  @override
  Widget build(BuildContext context) {
    final matches = childId == null
        ? <dynamic>[]
        : data.breeding.where((edge) => edge.child == childId).toList();

    return Column(
      children: [
        _PalAutocomplete(
          label: 'Target Pal',
          controller: childController,
          pals: data.pals,
          onSelected: (pal) => onChildSelected(pal.id),
        ),
        const SizedBox(height: 20),
        if (childId != null)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  Text(
                    '${matches.length} breeding combinations',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  ...matches.map((edge) {
                    final parentA = data.byId[edge.parentA];
                    final parentB = data.byId[edge.parentB];

                    return ListTile(
                      title: Row(
                        children: [
                          if (parentA != null)
                            PalAvatar(
                              pal: parentA,
                              radius: 14,
                            ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              parentA?.name ?? edge.parentA,
                            ),
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 8),
                            child: Text('+'),
                          ),
                          if (parentB != null)
                            PalAvatar(
                              pal: parentB,
                              radius: 14,
                            ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              parentB?.name ?? edge.parentB,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _PalAutocomplete extends StatelessWidget {
  const _PalAutocomplete({
    required this.label,
    required this.controller,
    required this.pals,
    required this.onSelected,
  });

  final String label;
  final TextEditingController controller;
  final List<Pal> pals;
  final ValueChanged<Pal> onSelected;

  @override
  Widget build(BuildContext context) {
    return Autocomplete<Pal>(
      displayStringForOption: (pal) => pal.name,
      optionsBuilder: (value) {
        if (value.text.isEmpty) {
          return const Iterable<Pal>.empty();
        }

        final query = value.text.toLowerCase();

        return pals.where(
              (pal) => pal.name.toLowerCase().contains(query),
        );
      },
      onSelected: (pal) {
        controller.text = pal.name;
        onSelected(pal);
      },
      fieldViewBuilder: (
          context,
          textController,
          focusNode,
          onSubmit,
          ) {
        return TextField(
          controller: textController,
          focusNode: focusNode,
          decoration: InputDecoration(
            labelText: label,
            border: const OutlineInputBorder(),
          ),
        );
      },
    );
  }
}

extension FirstOrNullExtension<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
