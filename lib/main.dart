import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/routes.dart';
import 'core/theme.dart';
import 'data/app_data.dart';
import 'state/app_settings.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final settings = AppSettings();
  await settings.load();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: settings),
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
      initialRoute: Routes.landing,
      routes: Routes.table,
    );
  }
}
