import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/breeding_plan.dart';
import '../models/roster_save.dart';

class StorageService {
  static const _plansKey = 'breeding_plans';
  static const _rosterKey = 'roster_save';

  static Future<List<BreedingPlan>> loadPlans() async {
    final prefs = await SharedPreferences.getInstance();

    final raw = prefs.getString(_plansKey);

    if (raw == null || raw.isEmpty) {
      return [];
    }

    final jsonList = jsonDecode(raw) as List;

    return jsonList
        .map((e) => BreedingPlan.fromJson(e))
        .toList();
  }

  static Future<void> savePlans(
    List<BreedingPlan> plans,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      _plansKey,
      jsonEncode(
        plans.map((e) => e.toJson()).toList(),
      ),
    );
  }
  static Future<void> saveRoster(
      RosterSave roster,
      ) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      _rosterKey,
      jsonEncode(
        roster.toJson(),
      ),
    );
  }
  static Future<RosterSave?> loadRoster() async {
    final prefs = await SharedPreferences.getInstance();

    final raw = prefs.getString(_rosterKey);

    if (raw == null || raw.isEmpty) {
      return null;
    }

    return RosterSave.fromJson(
      jsonDecode(raw),
    );
  }
}