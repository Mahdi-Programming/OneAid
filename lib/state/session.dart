import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'app_settings.dart';
import 'auth_state.dart';
import 'profile_state.dart';

/// Loads this user's saved data after signing in.
Future<void> startSession(BuildContext context, String uid) async {
  final profile = context.read<ProfileState>();
  final settings = context.read<AppSettings>();
  await profile.loadFor(uid);
  await settings.loadUser(uid);
}

/// Signs out and clears the user's data from memory.
void endSession(BuildContext context) {
  context.read<AuthState>().logout();
  context.read<ProfileState>().unload();
  context.read<AppSettings>().unloadUser();
}
