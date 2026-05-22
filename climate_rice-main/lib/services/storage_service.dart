import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:climate_rice/models/prediction_record.dart';
import 'package:climate_rice/models/user_profile.dart';

class StorageService {
  static const _profileKey = 'user_profile';
  static const _predictionsKey = 'prediction_history';
  static const _lastInputKey = 'last_field_input';

  Future<UserProfile> loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_profileKey);
    if (raw == null) return UserProfile.defaults;
    return UserProfile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> saveProfile(UserProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_profileKey, jsonEncode(profile.toJson()));
  }

  Future<List<PredictionRecord>> loadPredictions() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_predictionsKey) ?? [];
    return raw
        .map((s) => PredictionRecord.fromJson(
            jsonDecode(s) as Map<String, dynamic>))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<void> savePredictions(List<PredictionRecord> records) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _predictionsKey,
      records.map((r) => jsonEncode(r.toJson())).toList(),
    );
  }

  Future<void> clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_predictionsKey);
  }

  Future<Map<String, dynamic>?> loadLastInputJson() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_lastInputKey);
    if (raw == null) return null;
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  Future<void> saveLastInputJson(Map<String, dynamic> json) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lastInputKey, jsonEncode(json));
  }
}
