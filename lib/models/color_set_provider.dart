import 'package:flutter/widgets.dart';
import 'package:runway/models/app_settings.dart';
import 'package:runway/style/color_set.dart';

class ColorSetProvider extends ChangeNotifier {
  int _index;

  int get index => _index;
  ColorSet get current => ColorSet.values[_index];

  ColorSetProvider(this._index);

  /// Swaps the current color set with a new color set.
  void swap(int index, {force = false}) {
    if (!force && index == _index) return;

    _index = index;
    notifyListeners();
  }

  /// Saves the current color set.
  Future<void> save() async {
    AppSettings.colorSetIndex = _index;
    await AppSettings.save();
    notifyListeners();
  }
}
