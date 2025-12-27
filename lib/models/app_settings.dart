import 'package:isar_community/isar.dart';
import 'package:shared_preferences/shared_preferences.dart';

sealed class AppSettings {
  static final SharedPreferencesAsync _prefs = SharedPreferencesAsync();

  static late Id defaultAccountId;

  static Future<void> save() async {
    await _prefs.setInt("defaultAccountId", defaultAccountId);
  }

  static Future<void> load() async {
    defaultAccountId = (await _prefs.getInt("defaultAccountId")) ?? Isar.minId;
  }
}
