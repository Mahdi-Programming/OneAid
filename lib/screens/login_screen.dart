import 'package:flutter/material.dart';
import '../core/routes.dart';
import '../l10n/strings.dart';
import '../widgets/common_widgets.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _id = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _id.dispose();
    _password.dispose();
    super.dispose();
  }

  String? _validateId(String? v) {
    final s = (v ?? '').trim();
    if (s.isEmpty) return 'Enter your email or phone number';
    if (s.contains('@')) return null;
    return validatePhone(s);
  }

  void _login() {
    if (_formKey.currentState!.validate()) {
      final isAdmin = _id.text.trim().toLowerCase() == 'admin@oneaid.com';
      Navigator.pushReplacementNamed(
          context, isAdmin ? Routes.admin : Routes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(children: [
          AuthHeader(context.tr('welcome_back'), context.tr('login_sub')),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(children: [
                AppTextField(
                  label: context.tr('email_or_phone'),
                  icon: Icons.person_outline,
                  controller: _id,
                  keyboardType: TextInputType.emailAddress,
                  validator: _validateId,
                ),
                AppTextField(
                  label: context.tr('password'),
                  icon: Icons.lock_outline,
                  controller: _password,
                  obscure: true,
                  validator: (v) => (v == null || v.length < 6)
                      ? 'Password must be at least 6 characters'
                      : null,
                ),
                const SizedBox(height: 8),
                AppButton(label: context.tr('login'), onPressed: _login),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () =>
                      Navigator.pushReplacementNamed(context, Routes.register),
                  child: Text(context.tr('new_here')),
                ),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}
