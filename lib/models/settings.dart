import 'package:runway/utils/date_util.dart';
import 'package:shared_preferences/shared_preferences.dart';

sealed class AppSettings {
  static final SharedPreferencesAsync _prefs = SharedPreferencesAsync();

  static late Frequency payFrequency;
  static late DateTime payStartDate;

  static Future<void> save() async {
    await _prefs.setInt("payFrequency", payFrequency.index);
    await _prefs.setInt("payStartDate", payStartDate.millisecondsSinceEpoch);
  }

  static Future<void> load() async {
    payFrequency = Frequency.values[await _prefs.getInt("payFrequency") ?? 0];
    payStartDate = DateTime.fromMillisecondsSinceEpoch(
      await _prefs.getInt("payStartDate") ??
          DateUtil.today().millisecondsSinceEpoch,
    );
  }
}
