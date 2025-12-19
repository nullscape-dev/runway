import 'package:isar/isar.dart';
import 'package:runway/extensions/date_time_ext.dart';
import 'package:runway/models/recurring_date.dart';
import 'package:shared_preferences/shared_preferences.dart';

sealed class AppSettings {
  static final SharedPreferencesAsync _prefs = SharedPreferencesAsync();

  static late Id defaultAccountId;
  static late RecurringDate paySchedule;

  static Future<void> save() async {
    await _prefs.setInt("payFrequency", paySchedule.period.index);
    await _prefs.setInt(
      "payStartDate",
      paySchedule.origin.millisecondsSinceEpoch,
    );
    await _prefs.setInt("defaultAccountId", defaultAccountId);
  }

  static Future<void> load() async {
    paySchedule = RecurringDate()
      ..period = Period.values[await _prefs.getInt("payFrequency") ?? 0]
      ..origin = DateTime.fromMillisecondsSinceEpoch(
        await _prefs.getInt("payStartDate") ??
            DateTimeExt.today().millisecondsSinceEpoch,
      );
    defaultAccountId = (await _prefs.getInt("defaultAccountId")) ?? Isar.minId;
  }
}
