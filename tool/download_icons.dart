import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

Future<void> main() async {
  final jsonFile = File('assets/pal-data.json');

  if (!jsonFile.existsSync()) {
    print('assets/pal-data.json not found');
    return;
  }

  final outputDir = Directory('assets/icons');

  if (!outputDir.existsSync()) {
    outputDir.createSync(recursive: true);
  }

  final jsonData =
  jsonDecode(await jsonFile.readAsString())
  as Map<String, dynamic>;

  final pals =
  jsonData['pals'] as List<dynamic>;

  print('Found ${pals.length} pals');

  var success = 0;
  var failed = 0;

  for (final palData in pals) {
    try {
      final pal =
      palData as Map<String, dynamic>;

      final id = pal['id'].toString();
      final iconUrl = pal['icon'] as String?;

      if (iconUrl == null || iconUrl.isEmpty) {
        print('Skipping $id (no icon)');
        failed++;
        continue;
      }

      final response =
      await http.get(Uri.parse(iconUrl));

      if (response.statusCode != 200) {
        print(
          'Failed $id (${response.statusCode})',
        );
        failed++;
        continue;
      }

      final file =
      File('assets/icons/$id.png');

      await file.writeAsBytes(
        response.bodyBytes,
      );

      success++;

      if (success % 10 == 0) {
        print(
          'Downloaded $success icons...',
        );
      }
    } catch (e) {
      print('Error: $e');
      failed++;
    }
  }

  print('');
  print('Done');
  print('Downloaded: $success');
  print('Failed: $failed');
}