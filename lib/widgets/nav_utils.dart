import 'package:flutter/material.dart';

/// True when a screen is shown as a tab inside the home screen
/// (so it should not show a back arrow).
bool isHomeTab(BuildContext context) =>
    ModalRoute.of(context)?.settings.name == '/home';
