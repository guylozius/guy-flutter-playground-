import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

abstract class AbstractProfileService {
  Future<Map<String, dynamic>?> loadProfileMap();
  Future<void> saveProfileMap(Map<String, dynamic> map);
  Future<void> clearProfile();
}

class ProfileService implements AbstractProfileService {
  static const _key = 'user_profile';

  @override
  Future<Map<String, dynamic>?> loadProfileMap() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_key);
    if (jsonString == null) return null;
    try {
      return Map<String, dynamic>.from(jsonDecode(jsonString));
    } catch (e) {
      print("Error decoding Json: $e");
      return null;
    }
  }

  @override
  Future<void> saveProfileMap(Map<String, dynamic> map) async {
    final prefs = await SharedPreferences.getInstance();
    final JsonString = jsonEncode(map);
    await prefs.setString(_key, JsonString);
  }

  @override
  Future<void> clearProfile() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
