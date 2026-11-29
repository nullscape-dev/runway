import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:runway/models/premium.dart';

extension PremiumContextExt on BuildContext {
  Premium get premium => watch<Premium>();
}
