import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/routes.dart';
import '../l10n/strings.dart';
import '../state/auth_state.dart';
import '../state/profile_state.dart';
import '../state/session.dart';
import '../widgets/common_widgets.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  String? _group;
  bool _busy = false;
  bool _argsRead = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_argsRead) {
      _argsRead = true;
      final a = ModalRoute.of(context)?.settings.arguments;
      if (a is String && a.isNotEmpty) {
        (a.contains('@') ? _email : _phone).text = a;
      }
    }
  }

  @override
  void dispose() {
    for (final c in [_name, _phone, _email, _password, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    final auth = context.read<AuthState>();
    final profile = context.read<ProfileState>();
    final err = await auth.register(
        email: _email.text, phone: _phone.text, password: _password.text);
    if (!mounted) return;
    if (err != null) {
      setState(() => _busy = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.trr('dup_account'))));
      return;
    }
    await startSession(context, auth.currentId!);
    await profile.update((p) {
      p.name = _name.text.trim();
      p.phone = _phone.text.trim();
      p.email = _email.text.trim();
      p.bloodGroup = _group ?? '';
    });
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(context.trr('acct_created'))));
    Navigator.pushNamedAndRemoveUntil(context, Routes.home, (_) => false);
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
                  context.tr('create_account'), context.tr('join_sub')),
              Padding(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
                  child: Column(children: [
                    AppTextField(
                      label: context.tr('full_name'),
                      icon: Icons.person_outline,
                      controller: _name,
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? context.trr('v_name')
                          : null,
                    ),
                    AppTextField(
                      label: context.tr('phone'),
                      icon: Icons.phone_outlined,
                      controller: _phone,
                      keyboardType: TextInputType.phone,
                      validator: (v) => validatePhone(v) == null
                          ? null
                          : context.trr('v_phone'),
                    ),
                    AppTextField(
                      label: context.tr('email'),
                      icon: Icons.email_outlined,
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      validator: (v) => (v == null || !v.contains('@'))
                          ? context.trr('v_email')
                          : null,
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: DropdownButtonFormField<String>(
                        value: _group,
                        decoration: InputDecoration(
                            labelText: context.tr('blood_group'),
                            prefixIcon:
                                const Icon(Icons.bloodtype_outlined)),
                        items: [
                          for (final g in bloodGroups)
                            DropdownMenuItem(value: g, child: Text(g))
                        ],
                        onChanged: (v) => setState(() => _group = v),
                        validator: (v) =>
                            v == null ? context.trr('v_mygroup') : null,
                      ),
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
                    AppTextField(
                      label: context.tr('confirm_password'),
                      icon: Icons.lock_outline,
                      controller: _confirm,
                      obscure: true,
                      validator: (v) => v != _password.text
                          ? context.trr('v_match')
                          : null,
                    ),
                    const SizedBox(height: 8),
                    AppButton(
                        label: context.tr('create_account'),
                        onPressed: _busy ? null : _register),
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
