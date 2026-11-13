import 'package:flutter/material.dart';
import '../core/routes.dart';
import '../core/theme.dart';
import '../widgets/common_widgets.dart';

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

  Widget _chip(String text) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white24,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(text,
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.w600)),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(24, 56, 24, 40),
            decoration: const BoxDecoration(
              gradient: appGradient,
              borderRadius:
                  BorderRadius.vertical(bottom: Radius.circular(32)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(children: [
                  Icon(Icons.bloodtype, color: Colors.white, size: 28),
                  SizedBox(width: 8),
                  Text('OneAid',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w800)),
                ]),
                const SizedBox(height: 44),
                const Text('Find blood donors\nwhen every minute counts.',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 34,
                        height: 1.15,
                        fontWeight: FontWeight.w800)),
                const SizedBox(height: 14),
                const Text(
                    'Post an emergency request or register as a donor. '
                    'OneAid connects people who need blood with people who can give it.',
                    style: TextStyle(color: Colors.white70, height: 1.4)),
                const SizedBox(height: 24),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  _chip('All 8 blood groups'),
                  _chip('Live requests'),
                  _chip('Free to use'),
                ]),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(children: [
              _feature(Icons.search, 'Search donors',
                  'Filter by blood group and availability.'),
              _feature(Icons.bloodtype_outlined, 'Request blood',
                  'Share patient, hospital and urgency in one form.'),
              _feature(Icons.volunteer_activism, 'Become a donor',
                  'Keep your profile and availability up to date.'),
              const SizedBox(height: 8),
              AppButton(
                  label: 'Get started',
                  onPressed: () =>
                      Navigator.pushNamed(context, Routes.register)),
              const SizedBox(height: 10),
              AppButton(
                  label: 'I already have an account',
                  outlined: true,
                  onPressed: () =>
                      Navigator.pushNamed(context, Routes.login)),
            ]),
          ),
        ]),
      ),
    );
  }
}
