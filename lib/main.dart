import 'package:flutter/material.dart';
import 'core/routes.dart';
import 'core/theme.dart';

void main() => runApp(const OneAidApp());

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
