import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
import '../l10n/strings.dart';
import '../state/app_settings.dart';
import '../widgets/illustrations.dart';
import 'landing_screen.dart';
import 'onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 2800));

  @override
  void initState() {
    super.initState();
    _c.forward().whenComplete(_next);
  }

  void _next() {
    if (!mounted) return;
    final seen = context.read<AppSettings>().onboarded;
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 600),
        pageBuilder: (_, __, ___) =>
            seen ? const LandingScreen() : const OnboardingScreen(),
        transitionsBuilder: (_, a, __, child) =>
            FadeTransition(opacity: a, child: child),
      ),
    );
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  double _step(double a, double b, [Curve curve = Curves.easeOut]) =>
      curve.transform(((_c.value - a) / (b - a)).clamp(0.0, 1.0));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: AnimatedBuilder(
          animation: _c,
          builder: (_, __) {
            final logo = _step(0, .4, Curves.elasticOut);
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Opacity(
                  opacity: _step(0, .15),
                  child: Transform.scale(
                    scale: logo,
                    child: Container(
                      width: 104,
                      height: 104,
                      decoration: BoxDecoration(
                          gradient: appGradient,
                          borderRadius: BorderRadius.circular(30)),
                      child: const Icon(Icons.bloodtype,
                          color: Colors.white, size: 58),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Opacity(
                  opacity: _step(.25, .5),
                  child: const Text('OneAid',
                      style: TextStyle(
                          color: AppColors.ink,
                          fontSize: 32,
                          fontWeight: FontWeight.w800)),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: 220,
                  height: 56,
                  child: CustomPaint(
                      painter: HeartbeatPainter(_step(.35, .85))),
                ),
                const SizedBox(height: 12),
                Opacity(
                  opacity: _step(.75, 1),
                  child: Text(context.tr('splash_tag'),
                      style: const TextStyle(color: AppColors.muted)),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
