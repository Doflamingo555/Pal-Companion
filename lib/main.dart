import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'models/breeding_plan.dart';
import 'models/roster_save.dart';
import 'services/storage_service.dart';
import 'services/plan_builder.dart';
import 'models/pal.dart';
import 'models/pal_data.dart';
import 'models/breeding_edge.dart';
import 'models/solver_result.dart';
import 'utils/string_utils.dart';
import 'screens/plans_screen.dart';
import 'screens/breeding_calculator_screen.dart';
import 'screens/path_finder_widgets.dart';
import 'screens/my_pals_screen.dart';



void main() {
  runApp(const PalBreedingApp());
}

class PalBreedingApp extends StatelessWidget {
  const PalBreedingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Pal Breeding Path',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xff65d89d),
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xff101714),
        useMaterial3: true,
      ),
      home: const BreedingHomePage(),
    );
  }
}

class BreedingHomePage extends StatefulWidget {
  const BreedingHomePage({super.key});

  @override
  State<BreedingHomePage> createState() => _BreedingHomePageState();
}

class _BreedingHomePageState extends State<BreedingHomePage> {
  final targetController = TextEditingController(text: 'Anubis');
  final ownedController = TextEditingController();
  final requiredController = TextEditingController();
  final optionalController = TextEditingController();

  PalData? data;
  String? targetId;
  final owned = <String>{};
  final required = <String>{};
  final optional = <String>{};
  int selectedTab = 0;
  int ownedVersion = 0;
  int requiredVersion = 0;
  int optionalVersion = 0;
  int maxDepth = 8;
  String status = 'Loading data...';
  bool solving = false;
  List<BreedingPlan> plans = [];
  SolverResult? result;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  @override
  void dispose() {
    targetController.dispose();
    ownedController.dispose();
    requiredController.dispose();
    optionalController.dispose();
    super.dispose();
  }

  Future<void> loadData() async {
    final raw = await rootBundle.loadString('assets/pal-data.json');
    final loaded = PalData.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    final roster = await StorageService.loadRoster();
    final savedOwned = roster?.owned ?? [];
    final savedPlans =  await StorageService.loadPlans();
    final savedRequired = roster?.required ?? [];
    final savedOptional = roster?.optional ?? [];
    final savedTarget = roster?.targetId;
    setState(() {
      data = loaded;
      targetId = loaded.byName['anubis']?.id;
      owned
        ..clear()
        ..addAll(savedOwned);
      status = 'Loaded ${loaded.pals.length} pals.';
      plans = savedPlans;
      required
        ..clear()
        ..addAll(savedRequired);

      optional
        ..clear()
        ..addAll(savedOptional);
    });
    targetId = savedTarget ??
        loaded.byName['anubis']?.id;
  }

  Future<void> saveRoster() async {
    await StorageService.saveRoster(
      RosterSave(
        targetId: targetId,
        owned: owned.toList(),
        required: required.toList(),
        optional: optional.toList(),
      ),
    );
  }

  String get currentTitle {
    switch (selectedTab) {
      case 0:
        return '🎯 Path Finder';

      case 1:
        return '📋 Plans';

      case 2:
        return '🧮 Calculator';

      case 3:
        return '🐾 My Pals';

      default:
        return 'Pal Companion';
    }
  }

  Future<void> toggleStep(
      BreedingPlan plan,
      int stepIndex,
      ) async {
    setState(() {
      plan.steps[stepIndex].completed =
      !plan.steps[stepIndex].completed;
    });

    await StorageService.savePlans(
      plans,
    );
  }

  Future<void> deletePlan(
      BreedingPlan plan,
      ) async {
    setState(() {
      plans.remove(plan);
    });

    await StorageService.savePlans(plans);
  }

  Future<void> removeOwnedPal(
      String id,
      ) async {
    setState(() {
      owned.remove(id);
      ownedVersion++;
    });

    await saveRoster();
  }

  Future<void> renamePlan(
      BreedingPlan plan,
      ) async {
    final controller = TextEditingController(
      text: plan.name,
    );

    final value = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(
            'Rename Plan',
          ),
          content: TextField(
            controller: controller,
            autofocus: true,
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text(
                'Cancel',
              ),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(
                  context,
                  controller.text.trim(),
                );
              },
              child: const Text(
                'Save',
              ),
            ),
          ],
        );
      },
    );

    if (value == null) {
      return;
    }

    if (value.trim().isEmpty) {
      return;
    }

    if (value.trim() == plan.name) {
      return;
    }

    setState(() {
      plan.name = value;
    });

    await StorageService.savePlans(
      plans,
    );
  }

  Widget buildCurrentScreen(PalData loaded) {
    switch (selectedTab) {
      case 0:
        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '🎯 Target Pal',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),

                      const SizedBox(height: 12),

                      if (targetId != null &&
                          loaded.byId[targetId] != null)
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Theme.of(context)
                                .colorScheme
                                .surfaceContainerHighest,
                            borderRadius:
                            BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              PalAvatar(
                                pal: loaded.byId[targetId]!,
                                radius: 24,
                              ),

                              const SizedBox(width: 12),

                              Expanded(
                                child: Text(
                                  loaded.byId[targetId]!.name,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium,
                                ),
                              ),
                            ],
                          ),
                        ),

                      const SizedBox(height: 12),

                      PalField(
                        label: 'Search target pal',
                        controller: targetController,
                        pals: loaded.pals,
                        onSelected: (pal) =>
                            setState(() => targetId = pal.id),
                        onSubmitted: (_) => solve(),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      Text(
                        '⚙ Constraints',
                        style:
                        Theme.of(context).textTheme.titleMedium,
                      ),

                      const SizedBox(height: 16),

                      ChipEditor(
                        label: 'Must include',
                        controller: requiredController,
                        pals: loaded.pals,
                        ids: required,
                        byId: loaded.byId,
                        onAdd: () =>
                            addPal(requiredController, required),
                        onPick: (pal) => pickPal(
                          pal,
                          requiredController,
                          required,
                        ),
                        onRemove: (id) => setState(() {
                          required.remove(id);
                          requiredVersion++;
                        }),
                        version: requiredVersion,
                      ),

                      const SizedBox(height: 16),

                      ChipEditor(
                        label: 'Optional picks',
                        controller: optionalController,
                        pals: loaded.pals,
                        ids: optional,
                        byId: loaded.byId,
                        onAdd: () =>
                            addPal(optionalController, optional),
                        onPick: (pal) => pickPal(
                          pal,
                          optionalController,
                          optional,
                        ),
                        onRemove: (id) => setState(() {
                          optional.remove(id);
                          optionalVersion++;
                        }),
                        version: optionalVersion,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      Text(
                        '🔍 Search Depth',
                        style:
                        Theme.of(context).textTheme.titleMedium,
                      ),

                      const SizedBox(height: 12),

                      SegmentedButton<int>(
                        segments: const [
                          ButtonSegment(
                            value: 6,
                            label: Text('6'),
                          ),
                          ButtonSegment(
                            value: 7,
                            label: Text('7'),
                          ),
                          ButtonSegment(
                            value: 8,
                            label: Text('8'),
                          ),
                          ButtonSegment(
                            value: 9,
                            label: Text('9'),
                          ),
                          ButtonSegment(
                            value: 10,
                            label: Text('10'),
                          ),
                        ],
                        selected: {maxDepth},
                        onSelectionChanged: (selection) {
                          setState(() {
                            maxDepth = selection.first;
                          });
                        },
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              SizedBox(
                height: 56,
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: solving ? null : solve,
                  icon: solving
                      ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  )
                      : const Icon(Icons.search),
                  label: Text(
                    solving
                        ? 'Solving...'
                        : 'Find Breeding Chain',
                  ),
                ),
              ),

              const SizedBox(height: 12),

              Text(
                status,
                style: TextStyle(
                  color: Theme.of(context)
                      .colorScheme
                      .secondary,
                ),
              ),

              const SizedBox(height: 16),

              if (result != null)
                Padding(
                  padding:
                  const EdgeInsets.only(bottom: 12),
                  child: FilledButton.icon(
                    onPressed: saveCurrentPlan,
                    icon: const Icon(
                      Icons.bookmark_add,
                    ),
                    label: const Text(
                      'Save Plan',
                    ),
                  ),
                ),

              ResultView(
                result: result,
                data: loaded,
                maxDepth: maxDepth,
              ),
            ],
          ),
        );

      case 1:
        return PlansScreen(
          plans: plans,
          data: loaded,
          onToggleStep: toggleStep,
          onDeletePlan: deletePlan,
          onRenamePlan: renamePlan,
        );

      case 2:
        return BreedingCalculatorScreen(
          data: loaded,
        );
      case 3:
        return MyPalsScreen(
          loaded: loaded,
          ownedController: ownedController,
          owned: owned,
          ownedVersion: ownedVersion,
          onImportJson: importJson,
          onAddOwned: () => addPal(
            ownedController,
            owned,
          ),
          onPickOwned: (pal) => pickPal(
            pal,
            ownedController,
            owned,
          ),
          onRemoveOwned: removeOwnedPal,
        );

      default:
        return const SizedBox.shrink();
    }
  }

  Future<void> saveCurrentPlan() async {
    if (result == null) return;

    final target = data?.byId[result!.id];

    if (target == null) return;

    final plan = PlanBuilder.fromSolver(
      targetId: result!.id,
      planName:
      '${target.name} ${DateTime.now().month}/${DateTime.now().day}',
      solverNode: result!.node,
    );

    setState(() {
      plans.add(plan);
    });

    await StorageService.savePlans(plans);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Plan saved'),
      ),
    );
  }
  Future<void> solve() async {
    final loaded = data;
    if (loaded == null || solving) return;
    final target = readPal(targetController.text);
    if (target == null) {
      setState(() => status = 'Choose a target pal.');
      return;
    }
    if (owned.isEmpty) {
      setState(() => status = 'Add at least one owned pal.');
      return;
    }
    if (required.length > 10 || required.length + optional.length > 14) {
      setState(() => status = 'Too many must/optional pals for the mobile solver.');
      return;
    }

    setState(() {
      solving = true;
      targetId = target.id;
      status = 'Solving...';
      result = null;
    });

    await Future<void>.delayed(Duration.zero);
    final found = await findBestPath(
      data: loaded,
      targetId: target.id,
      ownedIds: owned.toList(),
      requiredIds: required.toList(),
      optionalIds: optional.difference(required).toList(),
      maxDepth: maxDepth,
    );

    setState(() {
      solving = false;
      result = found;
      status = found == null
          ? 'No path found within $maxDepth levels.'
          : 'Using palcalc data ${loaded.version}.';
    });
  }

  Pal? readPal(String value) => data?.byName[normalize(value)];

  void bumpVersion(Set<String> set) {
    if (identical(set, owned)) ownedVersion += 1;
    if (identical(set, required)) requiredVersion += 1;
    if (identical(set, optional)) optionalVersion += 1;
  }

  Future<void> addPal(
      TextEditingController controller,
      Set<String> set,
      ) async {
    final pal = readPal(controller.text);

    if (pal == null) {
      setState(() {
        status =
        'Unknown pal: ${controller.text.isEmpty ? 'blank' : controller.text}';
      });
      return;
    }
    if (set.contains(pal.id)) {
      return;
    }

    setState(() {
      set.add(pal.id);
      controller.clear();
      bumpVersion(set);
      status = '';
    });

    await saveRoster();
  }

  Future<void> pickPal(
      Pal pal,
      TextEditingController controller,
      Set<String> set,
      ) async {
    setState(() {
      set.add(pal.id);
      controller.clear();
      bumpVersion(set);
      result = null;
      status = '';
    });

    await saveRoster();
  }
  Future<void> importJson() async {
    final loaded = data;
    if (loaded == null) return;
    try {
      final pickedFile = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
        withData: true,
      );
      final file = pickedFile?.files.single;
      if (file == null) return;

      final raw = file.bytes != null ? utf8.decode(file.bytes!) : await File(file.path!).readAsString();
      final imported = jsonDecode(raw) as Map<String, dynamic>;
      final importedOwned = idsFromJson(imported['owned'], loaded);
      final importedRequired = idsFromJson(imported['required'], loaded);
      final importedOptional = idsFromJson(imported['optional'], loaded);
      final importedTarget = idFromJson(imported['target'], loaded);

      setState(() {
        owned
          ..clear()
          ..addAll(importedOwned);
        required
          ..clear()
          ..addAll(importedRequired);
        optional
          ..clear()
          ..addAll(importedOptional);
        ownedVersion += 1;
        requiredVersion += 1;
        optionalVersion += 1;
        if (importedTarget != null) {
          targetId = importedTarget;
          targetController.text = loaded.byId[importedTarget]?.name ?? '';
        }
        result = null;
        status = 'Imported ${owned.length} owned pals.';
        unawaited(
          saveRoster(),
        );
      });
    } catch (error) {
      setState(() => status = 'Could not import that JSON file.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final loaded = data;
    return Scaffold(
      appBar: AppBar(
        title: Text(currentTitle),
        actions: [
          IconButton(
            tooltip: 'Find path',
            onPressed: solving ? null : solve,
            icon: const Icon(Icons.route),
          ),
        ],
      ),
      body: loaded == null
          ? const Center(
        child: CircularProgressIndicator(),
      )
          : buildCurrentScreen(loaded),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedTab,
        onDestinationSelected: (index) {
          setState(() {
            selectedTab = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.explore),
            label: 'Path Finder',
          ),
          NavigationDestination(
            icon: Icon(Icons.checklist),
            label: 'Plans',
          ),
          NavigationDestination(
            icon: Icon(Icons.calculate),
            label: 'Calculator',
          ),
          NavigationDestination(
            icon: Icon(Icons.pets),
            label: 'My Pals',
          ),
        ],
      ),
    );
  }
}




Future<SolverResult?> findBestPath({
  required PalData data,
  required String targetId,
  required List<String> ownedIds,
  required List<String> requiredIds,
  required List<String> optionalIds,
  required int maxDepth,
}) async {
  final requiredIndex = {for (var i = 0; i < requiredIds.length; i++) requiredIds[i]: i};
  final optionalIndex = {for (var i = 0; i < optionalIds.length; i++) optionalIds[i]: i};
  final requiredFullMask = (1 << requiredIds.length) - 1;
  final states = {for (final pal in data.pals) pal.id: <String, SolverResult>{}};

  for (final id in ownedIds) {
    addState(
      states[id]!,
      SolverResult(
        id: id,
        cost: 0,
        depth: 0,
        requiredMask: bitFor(requiredIndex, id),
        optionalMask: bitFor(optionalIndex, id),
        node: OwnedNode(id),
      ),
      targetId,
    );
  }

  var changed = true;
  var loops = 0;
  while (changed && loops < maxDepth) {
    changed = false;
    loops += 1;
    for (var edgeIndex = 0; edgeIndex < data.breeding.length; edgeIndex += 1) {
      if (edgeIndex > 0 && edgeIndex % 1400 == 0) await Future<void>.delayed(Duration.zero);
      final edge = data.breeding[edgeIndex];
      final leftStates = states[edge.parentA]!;
      final rightStates = states[edge.parentB]!;
      if (leftStates.isEmpty || rightStates.isEmpty) continue;

      for (final left in leftStates.values.toList()) {
        for (final right in rightStates.values.toList()) {
          final depth = (left.depth > right.depth ? left.depth : right.depth) + 1;
          if (depth > maxDepth) continue;
          final candidate = SolverResult(
            id: edge.child,
            cost: left.cost + right.cost + 1,
            depth: depth,
            requiredMask: left.requiredMask | right.requiredMask | bitFor(requiredIndex, edge.child),
            optionalMask: left.optionalMask | right.optionalMask | bitFor(optionalIndex, edge.child),
            node: BreedNode(pal: edge.child, left: left.node, right: right.node),
          );
          if (addState(states[edge.child]!, candidate, targetId)) changed = true;
        }
      }
    }
  }

  final candidates = states[targetId]!.values
      .where((item) => (item.requiredMask & requiredFullMask) == requiredFullMask)
      .where((item) => item.node is BreedNode)
      .toList()
    ..sort((a, b) {
      final cost = a.cost.compareTo(b.cost);
      if (cost != 0) return cost;
      return popcount(b.optionalMask).compareTo(popcount(a.optionalMask));
    });
  return candidates.isEmpty ? null : candidates.first;
}

bool addState(Map<String, SolverResult> map, SolverResult candidate, String targetId) {
  for (final existing in map.values) {
    if (candidate.id == targetId && existing.node is OwnedNode && candidate.node is BreedNode) continue;
    if (dominates(existing, candidate)) return false;
  }
  for (final entry in map.entries.toList()) {
    if (dominates(candidate, entry.value)) map.remove(entry.key);
  }
  final key = '${candidate.requiredMask}:${candidate.optionalMask}:${candidate.depth}';
  final existing = map[key];
  if (existing != null && existing.cost <= candidate.cost && existing.depth <= candidate.depth) return false;
  map[key] = candidate;
  trimStateMap(map);
  return true;
}

bool dominates(SolverResult a, SolverResult b) {
  final hasRequired = (a.requiredMask | b.requiredMask) == a.requiredMask;
  final hasOptional = (a.optionalMask | b.optionalMask) == a.optionalMask;
  return a.cost <= b.cost && a.depth <= b.depth && hasRequired && hasOptional;
}

void trimStateMap(Map<String, SolverResult> map) {
  const maxStatesPerPal = 140;
  if (map.length <= maxStatesPerPal) return;
  final keep = map.entries.toList()
    ..sort((a, b) {
      final cost = a.value.cost.compareTo(b.value.cost);
      if (cost != 0) return cost;
      final depth = a.value.depth.compareTo(b.value.depth);
      if (depth != 0) return depth;
      final required = popcount(b.value.requiredMask).compareTo(popcount(a.value.requiredMask));
      if (required != 0) return required;
      return popcount(b.value.optionalMask).compareTo(popcount(a.value.optionalMask));
    });
  map
    ..clear()
    ..addEntries(keep.take(maxStatesPerPal));
}

int bitFor(Map<String, int> index, String id) {
  final value = index[id];
  return value == null ? 0 : 1 << value;
}

int popcount(int value) {
  var count = 0;
  var current = value;
  while (current != 0) {
    current &= current - 1;
    count += 1;
  }
  return count;
}




Set<String> idsFromJson(Object? value, PalData data) {
  if (value is! List) return <String>{};
  return value.map((item) => idFromJson(item, data)).whereType<String>().toSet();
}

String? idFromJson(Object? value, PalData data) {
  if (value is! String) return null;
  if (data.byId.containsKey(value)) return value;
  return data.byName[normalize(value)]?.id;
}
