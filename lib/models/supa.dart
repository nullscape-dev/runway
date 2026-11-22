import 'package:supabase_flutter/supabase_flutter.dart';

sealed class Supa {
  static Future<void> init() async {
    await Supabase.initialize(
      url: 'https://sbethejuplhhemkoncqv.supabase.co',
      publishableKey: 'sb_publishable_9of0QeJ7ol-TokzZ5d1kRw_Zh-I48D2',
    );
  }

  static SupabaseClient get client => Supabase.instance.client;
  static bool get isAuthenticated => client.auth.currentUser != null;
  static User? get user => client.auth.currentUser;
}
