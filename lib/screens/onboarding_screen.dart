import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/routes.dart';
import '../core/theme.dart';
import '../l10n/strings.dart';
import '../state/app_settings.dart';
import '../widgets/common_widgets.dart';
import '../widgets/illustrations.dart';
import '../widgets/language_toggle.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await context.read<AppSettings>().finishOnboarding();
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, Routes.landing);
  }

  @override
  Widget build(BuildContext context) {
    final last = _page == 2;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 12, 0),
                child: Row(children: [
                  const LanguageToggle(),
                  const Spacer(),
                  TextButton(
                      onPressed: _finish, child: Text(context.tr('skip'))),
                ]),
              ),
              Expanded(
                child: PageView(
                  controller: _controller,
                  onPageChanged: (i) => setState(() => _page = i),
                  children: [
                    for (var i = 0; i < 3; i++)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 28),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            OnboardArt(i),
                            const SizedBox(height: 32),
                            Text(context.tr('ob${i + 1}_t'),
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                    fontSize: 26,
                                    height: 1.25,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.ink)),
                            const SizedBox(height: 12),
                            Text(context.tr('ob${i + 1}_d'),
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                    color: AppColors.muted, height: 1.5)),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < 3; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: i == _page ? 26 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: i == _page
                            ? AppColors.primary
                            : AppColors.border,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(24),
                child: AppButton(
                  label: context.tr(last ? 'get_started' : 'next'),
                  onPressed: last
                      ? _finish
                      : () => _controller.nextPage(
                          duration: const Duration(milliseconds: 350),
                          curve: Curves.easeOut),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
