import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:isar_community/isar.dart';
import 'package:provider/provider.dart';
import 'package:runway/models/account.dart';
import 'package:runway/models/account_state.dart';
import 'package:runway/models/database.dart';
import 'package:runway/models/app_settings.dart';
import 'package:runway/style/app_theme.dart';
import 'package:runway/views/home_view.dart';
import 'package:runway/views/onboarding_view.dart';
import 'package:runway/views/settings_view.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  await Database.init();
  await AppSettings.load();

  Account current;
  bool onboard;
  if (await Database.accounts.isEmpty()) {
    final account = Database.accounts.create();
    current = account;
    onboard = true;
  } else {
    Account? account = await Database.accounts.get(
      AppSettings.defaultAccountId,
    );
    if (account == null) {
      account = (await Database.isar.accounts.where().findFirst())!;
      AppSettings.defaultAccountId = account.id;
      await AppSettings.save();
    }
    current = account;
    onboard = false;
  }

  runApp(
    ChangeNotifierProvider(
      create: (_) => AccountState(current),
      child: MyApp(onboard: onboard),
    ),
  );
}

class MyApp extends StatelessWidget {
  final bool onboard;
  const MyApp({super.key, required this.onboard});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Runway',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      home: onboard ? OnboardingView() : HomeView(),
      routes: {
        '/home': (context) => HomeView(),
        '/settings': (context) => SettingsView(),
      },
    );
  }
}
