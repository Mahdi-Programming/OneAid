import 'package:flutter/material.dart';
import '../core/theme.dart';
import 'language_toggle.dart';

const bloodGroups = ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'];

class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool outlined;
  final IconData? icon;
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.outlined = false,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final shape =
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(12));
    final child = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[Icon(icon, size: 20), const SizedBox(width: 8)],
        Text(label),
      ],
    );
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: outlined
          ? OutlinedButton(
              onPressed: onPressed,
              style: OutlinedButton.styleFrom(shape: shape),
              child: child)
          : FilledButton(
              onPressed: onPressed,
              style: FilledButton.styleFrom(shape: shape),
              child: child),
    );
  }
}

class AppTextField extends StatelessWidget {
  final String label;
  final IconData icon;
  final TextEditingController? controller;
  final bool obscure;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  const AppTextField({
    super.key,
    required this.label,
    required this.icon,
    this.controller,
    this.obscure = false,
    this.keyboardType,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        obscureText: obscure,
        keyboardType: keyboardType,
        validator: validator,
        decoration:
            InputDecoration(labelText: label, prefixIcon: Icon(icon)),
      ),
    );
  }
}

class BloodGroupSelector extends StatelessWidget {
  final String? selected;
  final ValueChanged<String?> onChanged;
  final bool allowAll;
  const BloodGroupSelector({
    super.key,
    required this.selected,
    required this.onChanged,
    this.allowAll = false,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        if (allowAll)
          ChoiceChip(
            label: const Text('All'),
            selected: selected == null,
            onSelected: (_) => onChanged(null),
          ),
        for (final g in bloodGroups)
          ChoiceChip(
            label: Text(g),
            selected: selected == g,
            onSelected: (_) => onChanged(g),
          ),
      ],
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String text;
  const SectionTitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 8, bottom: 10),
        child: Text(text,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
      );
}

class EmptyState extends StatelessWidget {
  final String message;
  const EmptyState(this.message, {super.key});

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.black54)),
        ),
      );
}

/// Phone validation used on sign up, login and when adding donors.
String? validatePhone(String? v) {
  final p = (v ?? '').trim().replaceAll(RegExp(r'[\s-]'), '');
  if (p.isEmpty) return 'Phone number is required';
  if (!RegExp(r'^(\+?88)?01[3-9]\d{8}$').hasMatch(p)) {
    return 'Enter a valid number, e.g. 01712345678';
  }
  return null;
}

class AuthHeader extends StatelessWidget {
  final String title, subtitle;
  const AuthHeader(this.title, this.subtitle, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(12, 48, 24, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              if (Navigator.canPop(context))
                IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back, color: AppColors.ink))
              else
                const SizedBox(width: 12),
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                    gradient: appGradient,
                    borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.bloodtype,
                    color: Colors.white, size: 20),
              ),
              const SizedBox(width: 8),
              const Text('OneAid',
                  style: TextStyle(
                      color: AppColors.ink,
                      fontWeight: FontWeight.w800,
                      fontSize: 18)),
              const Spacer(),
              const LanguageToggle(),
            ]),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.only(left: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          color: AppColors.ink,
                          fontSize: 28,
                          fontWeight: FontWeight.w800)),
                  const SizedBox(height: 6),
                  Text(subtitle,
                      style: const TextStyle(color: AppColors.muted)),
                ],
              ),
            ),
          ],
        ),
      );
}
