import 'package:flutter/material.dart';

import '../models/pal.dart';
import '../models/pal_data.dart';
import 'path_finder_widgets.dart';

class MyPalsScreen extends StatelessWidget {
  const MyPalsScreen({
    super.key,
    required this.loaded,
    required this.ownedController,
    required this.owned,
    required this.ownedVersion,
    required this.onImportJson,
    required this.onAddOwned,
    required this.onPickOwned,
    required this.onRemoveOwned,
  });

  final PalData loaded;

  final TextEditingController ownedController;

  final Set<String> owned;

  final int ownedVersion;

  final VoidCallback onImportJson;
  final VoidCallback onAddOwned;

  final ValueChanged<Pal> onPickOwned;
  final ValueChanged<String> onRemoveOwned;

@override
Widget build(BuildContext context) {
final ownedPals = owned
.map((id) => loaded.byId[id])
.whereType<Pal>()
.toList()
..sort(
(a, b) => a.name.compareTo(b.name),
);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        FilledButton.icon(
          onPressed: onImportJson,
          icon: const Icon(Icons.upload_file),
          label: const Text(
            'Import JSON',
          ),
        ),

        const SizedBox(height: 20),
        const SizedBox(height: 8),

        Text(
          'Long press a pal to remove it.',
          style: Theme.of(context)
              .textTheme
              .bodySmall,
        ),

        const SizedBox(height: 20),

        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: PalField(
                    key: ValueKey('owned-$ownedVersion'),
                    label: 'Add Pal',
                    controller: ownedController,
                    pals: loaded.pals,
                    excludedIds: owned,
                    onSelected: onPickOwned,
                    onSubmitted: (_) => onAddOwned(),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: onAddOwned,
                  icon: const Icon(Icons.add),
                ),
              ],
            ),

            const SizedBox(height: 20),

  Text(
  'Owned Pals (${owned.length})',
  style: Theme.of(context).textTheme.titleLarge,
  ),

  const SizedBox(height: 12),

  GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: ownedPals.length,
              gridDelegate:
              const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                childAspectRatio: 0.85,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemBuilder: (context, index) {
              final pal = ownedPals[index];

                return Card(
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onLongPress: () {
                      onRemoveOwned(pal.id);
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Column(
                        mainAxisAlignment:
                        MainAxisAlignment.center,
                        children: [
                          PalAvatar(
                            pal: pal,
                            radius: 36,
                          ),

                          const SizedBox(height: 8),

                          Text(
                            pal.name,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow:
                            TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ],
    );
  }
}