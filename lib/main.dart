import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/routes.dart';
import 'core/theme.dart';
import 'data/app_data.dart';
import 'state/app_settings.dart';
import 'widgets/phone_frame.dart';
import 'state/auth_state.dart';
import 'state/profile_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final settings = AppSettings();
  await settings.load();
  final profile = ProfileState();
  final auth = AuthState();
  await auth.load();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider.value(value: profile),
        ChangeNotifierProvider.value(value: auth),
        ChangeNotifierProvider.value(value: AppData.instance),
      ],
      child: const OneAidApp(),
    ),
  );
}

class OneAidApp extends StatelessWidget {
  const OneAidApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'OneAid',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      initialRoute: Routes.splash,
      routes: Routes.table,
      builder: (context, child) =>
          PhoneFrame(child: child ?? const SizedBox()),
    );
  }
}
