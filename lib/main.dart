import 'package:flutter/material.dart';
import 'package:isar/isar.dart';
import 'package:runway/models/database.dart';
import 'package:runway/models/expense.dart';
import 'package:runway/models/settings.dart';
import 'package:runway/style/app_theme.dart';
import 'package:runway/views/home_view.dart';
import 'package:runway/views/settings_view.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Database.init();
  await AppSettings.load();

  if (await Database.accounts.isEmpty()) {
    final account = Database.accounts.create();
    Database.accounts.save(account);

    // TODO: Start onboarding
  }

  runApp(const MyApp());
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
