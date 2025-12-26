import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:isar/isar.dart';
import 'package:provider/provider.dart';
import 'package:runway/models/account.dart';
import 'package:runway/models/account_state.dart';
import 'package:runway/models/database.dart';
import 'package:runway/models/app_settings.dart';
import 'package:runway/style/app_theme.dart';
import 'package:runway/views/home_view.dart';
import 'package:runway/views/settings_view.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  await Database.init();
  await AppSettings.load();

  Account current;
  if (await Database.accounts.isEmpty()) {
    final account = Database.accounts.create();
    Database.accounts.save(account);
    current = account;

    // TODO: Start onboarding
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
  }

  runApp(
    ChangeNotifierProvider(
      create: (_) => AccountState(current),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Runway',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      routes: {
        '/': (context) => HomeView(),
        '/settings': (context) => SettingsView(),
      },
      initialRoute: '/',
    );
  }
}
