import 'package:flutter/widgets.dart';
import 'package:runway/models/account.dart';

class AccountState extends ChangeNotifier {
  Account _current;
  Account get current => _current;

  AccountState(this._current);

  void switchAccount(Account account) {
    if (_current.id == account.id) return;
    _current = account;
    notifyListeners();
  }
}
