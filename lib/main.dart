import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:runway/extensions/premium_context_ext.dart';
import 'package:runway/models/account.dart';
import 'package:runway/models/account_state.dart';
import 'package:runway/models/color_set_provider.dart';
import 'package:runway/models/database.dart';
import 'package:runway/models/app_settings.dart';
import 'package:runway/models/premium.dart';
import 'package:runway/models/supa.dart';
import 'package:runway/style/app_theme.dart';
import 'package:runway/style/color_set.dart';
import 'package:runway/views/expenses_view.dart';
import 'package:runway/views/account_selection_view.dart';
import 'package:runway/views/home_view.dart';
import 'package:runway/views/signin_view.dart';
import 'package:runway/views/onboarding_view.dart';
import 'package:runway/views/premium_view.dart';
import 'package:runway/views/settings_view.dart';
import 'package:runway/views/support_view.dart';
import 'package:runway/views/user_view.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  await Database.init();
  await AppSettings.load();
  await Supa.init();

  final premium = Premium();
  await premium.init();

  Account current;
  bool onboard;
  if (await Database.accounts.isEmpty()) {
    final account = Database.accounts.create();
    current = account;
    onboard = true;
  } else {
    current = await AppSettings.findDefaultAccount();
    await Database.expenses.processOverdueExpenses();
    onboard = false;
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AccountState(current)),
        ChangeNotifierProvider(
          create: (_) => ColorSetProvider(AppSettings.colorSetIndex),
        ),
        ChangeNotifierProvider.value(value: premium),
      ],
      child: MyApp(onboard: onboard),
    ),
  );
}

class MyApp extends StatefulWidget {
  final bool onboard;
  const MyApp({super.key, required this.onboard});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Future<void> didChangeAppLifecycleState(AppLifecycleState state) async {
    if (state == AppLifecycleState.resumed) {
      await Database.expenses.processOverdueExpenses();
    }
  }

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    late ColorSet colors;
    if (context.premium.isActiveLazy()) {
      colors = context.watch<ColorSetProvider>().current;
    } else {
      colors = ColorSet.runway;
    }

    return MaterialApp(
      title: 'Runway',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.buildTheme(Brightness.light, colors),
      darkTheme: AppTheme.buildTheme(Brightness.dark, colors),
      home: widget.onboard ? OnboardingView() : HomeView(),
      routes: {
        '/home': (context) => HomeView(),
        '/expenses': (context) => ExpensesView(),
        '/accounts': (context) => AccountSelectionView(),
        '/settings': (context) => SettingsView(),
        '/support': (context) => SupportView(),
        '/premium': (context) => PremiumView(),
        '/signin': (context) => SigninView(),
        '/user': (context) => UserView(),
      },
    );
  }
}
