import 'package:flutter/foundation.dart';
import 'package:runway/models/supa.dart';

sealed class Premium {
  static late bool _isActiveCache;
  static DateTime _cacheExpiresAt = DateTime.now();

  static Future<void> init() => refresh(force: true);

  /// Checks whether premium is currently active.
  /// Setting [force] to true will refresh the cache.
  static Future<bool> isActive({bool force = false}) async {
    await refresh(force: force);
    return _isActiveCache;
  }

  /// Checks whether premium is currently active and will refresh
  /// in the background if necessary.
  static bool isActiveLazy() {
    refresh();
    return _isActiveCache;
  }

  static Future<void> refresh({bool force = false}) async {
    if (force || DateTime.now().isAfter(_cacheExpiresAt)) {
      _isActiveCache = await _readSubscription();
      _cacheExpiresAt = DateTime.now().add(Duration(minutes: 15));
    }
  }

  static Future<bool> _readSubscription() async {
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
