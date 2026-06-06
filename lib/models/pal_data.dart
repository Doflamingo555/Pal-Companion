import 'pal.dart';
import 'breeding_edge.dart';
import '../utils/string_utils.dart';

class PalData {
  PalData({required this.version, required this.pals, required this.breeding})
      : byId = {for (final pal in pals) pal.id: pal},
        byName = {for (final pal in pals) normalize(pal.name): pal};

  factory PalData.fromJson(Map<String, dynamic> json) {
    return PalData(
      version: json['version'] as String,
      pals: (json['pals'] as List<dynamic>).map((item) => Pal.fromJson(item as Map<String, dynamic>)).toList(),
      breeding: (json['breeding'] as List<dynamic>)
          .map((item) => BreedingEdge.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  final String version;
  final List<Pal> pals;
  final List<BreedingEdge> breeding;
  final Map<String, Pal> byId;
  final Map<String, Pal> byName;
}
