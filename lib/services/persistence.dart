import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class PersistenceService {
  static const String _stateKey = 'daybook_rpg_state';

  Future<void> saveState(Map<String, dynamic> stateJson) async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String jsonString = jsonEncode(stateJson);
      await prefs.setString(_stateKey, jsonString);
    } catch (e) {
      print('Error saving state to shared_preferences: $e');
    }
  }

  Future<Map<String, dynamic>?> loadState() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? jsonString = prefs.getString(_stateKey);
      if (jsonString != null) {
        return jsonDecode(jsonString) as Map<String, dynamic>;
      }
    } catch (e) {
      print('Error loading state from shared_preferences: $e');
    }
    return null;
  }

  Future<void> clearAllData() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove(_stateKey);
  }
}
