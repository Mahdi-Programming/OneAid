import 'package:flutter/material.dart';
import '../core/routes.dart';
import '../core/theme.dart';
import '../l10n/strings.dart';
import '../widgets/common_widgets.dart';
import '../widgets/language_toggle.dart';

class LandingScreen extends StatelessWidget {
  const LandingScreen({super.key});

  Widget _feature(IconData icon, String title, String text) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
                color: AppColors.tint,
                borderRadius: BorderRadius.circular(14)),
            child: Icon(icon, color: AppColors.primary),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 15)),
                const SizedBox(height: 2),
                Text(text, style: const TextStyle(color: AppColors.muted)),
              ],
            ),
          ),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 56, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                        gradient: appGradient,
                        borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.bloodtype, color: Colors.white),
                  ),
                  const SizedBox(width: 10),
                  const Text('OneAid',
                      style: TextStyle(
                          color: AppColors.ink,
                          fontSize: 22,
                          fontWeight: FontWeight.w800)),
                  const Spacer(),
                  const LanguageToggle(),
                ]),
                const SizedBox(height: 28),
                Center(
                  child: Container(
                    width: 210,
                    height: 210,
                    decoration: const BoxDecoration(
                        color: AppColors.tint, shape: BoxShape.circle),
                    child: const Icon(Icons.bloodtype,
                        size: 104, color: AppColors.primary),
                  ),
                ),
                const SizedBox(height: 28),
                Text.rich(
                  TextSpan(children: [
                    TextSpan(text: context.tr('tagline_1')),
                    TextSpan(
                        text: context.tr('tagline_2'),
                        style: const TextStyle(color: AppColors.primary)),
                  ]),
                  style: const TextStyle(
                      fontSize: 30,
                      height: 1.3,
                      fontWeight: FontWeight.w800,
                      color: AppColors.ink),
                ),
                const SizedBox(height: 12),
                Text(context.tr('landing_sub'),
                    style: const TextStyle(
                        color: AppColors.muted, height: 1.5)),
                const SizedBox(height: 28),
                _feature(Icons.search, context.tr('f1_t'), context.tr('f1_d')),
                _feature(Icons.bloodtype_outlined, context.tr('f2_t'),
                    context.tr('f2_d')),
                _feature(Icons.volunteer_activism, context.tr('f3_t'),
                    context.tr('f3_d')),
                const SizedBox(height: 8),
                AppButton(
                    label: context.tr('get_started'),
                    onPressed: () =>
                        Navigator.pushNamed(context, Routes.register)),
                const SizedBox(height: 10),
                AppButton(
                    label: context.tr('have_account'),
                    outlined: true,
                    onPressed: () =>
                        Navigator.pushNamed(context, Routes.login)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
