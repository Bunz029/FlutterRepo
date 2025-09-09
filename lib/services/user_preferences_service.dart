import 'package:shared_preferences/shared_preferences.dart';

class UserPreferencesService {
  static const String _isFirstTimeKey = 'is_first_time';
  
  /// Check if this is the first time the user is opening the app
  static Future<bool> isFirstTime() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_isFirstTimeKey) ?? true;
  }
  
  /// Mark that the user has completed the first-time experience
  static Future<void> setFirstTimeCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_isFirstTimeKey, false);
  }
  
  /// Reset first-time flag (useful for testing)
  static Future<void> resetFirstTime() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_isFirstTimeKey, true);
  }
}
