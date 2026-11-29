import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:runway/models/supa.dart';

class Premium extends ChangeNotifier {
  static late Premium instance;

  late bool _isActiveCache;
  DateTime _cacheExpiresAt = DateTime.now();

  Future<void> init() async {
    instance = this;
    await refresh(force: true);
  }

  /// Checks whether premium is currently active.
  /// Setting [force] to true will refresh the cache.
  Future<bool> isActive({bool force = false}) async {
    await refresh(force: force);
    return _isActiveCache;
  }

  /// Checks whether premium is currently active and will refresh
  /// in the background if necessary.
  bool isActiveLazy() {
    refresh();
    return _isActiveCache;
  }

  Future<void> refresh({bool force = false}) async {
    if (force || DateTime.now().isAfter(_cacheExpiresAt)) {
      _isActiveCache = await _readSubscription();
      _cacheExpiresAt = DateTime.now().add(Duration(minutes: 15));
      notifyListeners();
    }
  }

  Future<bool> _readSubscription() async {
    if (Supa.user == null) return false;
    try {
      final result = await Supa.client
          .from('user_subscriptions')
          .select()
          .eq('user_id', Supa.user!.id)
          .maybeSingle();
      if (result == null) return false;

      final status = result['status'] as String;
      final expiresAt = DateTime.parse(result['expires_at'] as String);

      if (status == 'active' && DateTime.now().isBefore(expiresAt)) {
        return true;
      } else {
        return false;
      }
    } catch (e) {
      debugPrint('⚠️ Failed to read subscription: $e');
      return false;
    }
  }
}

extension PremiumGetter on BuildContext {
  Premium get premium => watch<Premium>();
}
