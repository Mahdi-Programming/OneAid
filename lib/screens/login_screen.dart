import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/routes.dart';
import '../core/theme.dart';
import '../l10n/strings.dart';
import '../state/auth_state.dart';
import '../state/session.dart';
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
  String? _error;
  bool _offerSignup = false;
  bool _busy = false;

  @override
  void dispose() {
    _id.dispose();
    _password.dispose();
    super.dispose();
  }

  String? _validateId(String? v) {
    final s = (v ?? '').trim();
    if (s.isEmpty) return context.trr('v_idreq');
    if (s.contains('@')) return null;
    return validatePhone(s) == null ? null : context.trr('v_phone');
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
      _offerSignup = false;
    });
    final auth = context.read<AuthState>();
    final result = await auth.login(_id.text, _password.text);
    if (!mounted) return;
    if (result == LoginResult.ok) {
      if (!auth.isAdmin) await startSession(context, auth.currentId!);
      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(
          context, auth.isAdmin ? Routes.admin : Routes.home, (_) => false);
    } else {
      setState(() {
        _busy = false;
        _offerSignup = result == LoginResult.notFound;
        _error = context.trr(
            result == LoginResult.notFound ? 'no_account' : 'wrong_pass');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: SingleChildScrollView(
            child: Column(children: [
              AuthHeader(
                  context.tr('welcome_back'), context.tr('login_sub')),
              Padding(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
                  child: Column(children: [
                    if (_error != null)
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.tint,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(_error!,
                                style: const TextStyle(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w600)),
                            if (_offerSignup)
                              TextButton(
                                style: TextButton.styleFrom(
                                    padding: EdgeInsets.zero,
                                    alignment: Alignment.centerLeft),
                                onPressed: () => Navigator.pushReplacementNamed(
                                    context, Routes.register,
                                    arguments: _id.text.trim()),
                                child: Text(context.tr('create_account')),
                              ),
                          ],
                        ),
                      ),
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
                          ? context.trr('v_pass')
                          : null,
                    ),
                    const SizedBox(height: 8),
                    AppButton(
                        label: context.tr('login'),
                        onPressed: _busy ? null : _login),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: () => Navigator.pushReplacementNamed(
                          context, Routes.register),
                      child: Text(context.tr('new_here')),
                    ),
                  ]),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
