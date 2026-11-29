import 'package:flutter/widgets.dart';
import 'package:runway/models/account.dart';
import 'package:runway/models/database.dart';

class AccountState extends ChangeNotifier {
  Account _current;
  Account get current => _current;

  AccountState(this._current);

  /// Swaps the current account with a new account.
  void swap(Account account, {force = false}) {
    if (!force && _current.id == account.id) return;

    _current = account;
    notifyListeners();
  }

  /// Saves the current account.
  Future<void> save() async {
    await Database.accounts.save(_current);
    notifyListeners();
  }
}
