import 'package:flutter/material.dart';
import '../core/routes.dart';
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

  @override
  void dispose() {
    for (final c in [_name, _phone, _email, _password, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  void _register() {
    if (_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Account created')));
      Navigator.pushReplacementNamed(context, Routes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(children: [
          const AuthHeader('Create account', 'Join OneAid in under a minute.'),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(children: [
                AppTextField(
                  label: 'Full name',
                  icon: Icons.person_outline,
                  controller: _name,
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Enter your name'
                      : null,
                ),
                AppTextField(
                  label: 'Phone number',
                  icon: Icons.phone_outlined,
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  validator: validatePhone,
                ),
                AppTextField(
                  label: 'Email',
                  icon: Icons.email_outlined,
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) => (v == null || !v.contains('@'))
                      ? 'Enter a valid email address'
                      : null,
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: DropdownButtonFormField<String>(
                    value: _group,
                    decoration: const InputDecoration(
                        labelText: 'Blood group',
                        prefixIcon: Icon(Icons.bloodtype_outlined)),
                    items: [
                      for (final g in bloodGroups)
                        DropdownMenuItem(value: g, child: Text(g))
                    ],
                    onChanged: (v) => setState(() => _group = v),
                    validator: (v) =>
                        v == null ? 'Select your blood group' : null,
                  ),
                ),
                AppTextField(
                  label: 'Password',
                  icon: Icons.lock_outline,
                  controller: _password,
                  obscure: true,
                  validator: (v) => (v == null || v.length < 6)
                      ? 'Password must be at least 6 characters'
                      : null,
                ),
                AppTextField(
                  label: 'Confirm password',
                  icon: Icons.lock_outline,
                  controller: _confirm,
                  obscure: true,
                  validator: (v) =>
                      v != _password.text ? 'Passwords do not match' : null,
                ),
                const SizedBox(height: 8),
                AppButton(label: 'Create account', onPressed: _register),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}
