import 'package:isar_community/isar.dart';
import 'package:runway/models/account.dart';
import 'package:runway/models/database.dart';
import 'package:shared_preferences/shared_preferences.dart';

sealed class AppSettings {
  static final SharedPreferencesAsync _prefs = SharedPreferencesAsync();

  static late Id defaultAccountId;
  static late int colorSetIndex;

  /// Gets the default account or if null, finds the first.
  static Future<Account> findDefaultAccount() async {
    Account? account = await Database.accounts.get(defaultAccountId);
    if (account == null) {
      account = (await Database.isar.accounts.where().findFirst())!;
      defaultAccountId = account.id;
      await save();
    }

    return account;
  }

  static Future<void> save() async {
    await _prefs.setInt("defaultAccountId", defaultAccountId);
    await _prefs.setInt('colorSetIndex', colorSetIndex);
  }

  static Future<void> load() async {
    defaultAccountId = (await _prefs.getInt("defaultAccountId")) ?? Isar.minId;
    colorSetIndex = (await _prefs.getInt('colorSetIndex')) ?? 0;
  }
}
