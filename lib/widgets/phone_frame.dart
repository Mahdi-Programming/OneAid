import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import '../core/theme.dart';

/// On wide web screens, shows the app inside a phone-shaped frame with a
/// branded backdrop. On real devices and narrow windows it does nothing.
class PhoneFrame extends StatelessWidget {
  final Widget child;
  const PhoneFrame({super.key, required this.child});

  Widget _point(IconData icon, String text) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Row(children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
                color: AppColors.tint,
                borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: AppColors.primary, size: 20),
          ),
          const SizedBox(width: 12),
          Text(text,
              style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.ink)),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    if (!kIsWeb) return child;
    return LayoutBuilder(builder: (context, c) {
      if (c.maxWidth < 700) return child;
      final h = (c.maxHeight - 40).clamp(560.0, 844.0);
      const w = 390.0;
      final showInfo = c.maxWidth >= 1000;
      final mq = MediaQuery.of(context);

      final phone = Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color(0xFF1B1B1D),
          borderRadius: BorderRadius.circular(54),
          boxShadow: const [
            BoxShadow(
                color: Color(0x33000000), blurRadius: 40, offset: Offset(0, 20))
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(44),
          child: SizedBox(
            width: w,
            height: h,
            child: Stack(children: [
              MediaQuery(
                data: mq.copyWith(
                  size: Size(w, h),
                  padding: const EdgeInsets.only(top: 30),
                  viewPadding: const EdgeInsets.only(top: 30),
                ),
                child: ColoredBox(color: Colors.white, child: child),
              ),
              Positioned(
                top: 9,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    width: 92,
                    height: 24,
                    decoration: BoxDecoration(
                        color: const Color(0xFF1B1B1D),
                        borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
            ]),
          ),
        ),
      );

      return Material(
        color: Colors.transparent,
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFFFFFFF), Color(0xFFFDECEA)],
            ),
          ),
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (showInfo) ...[
                  SizedBox(
                    width: 380,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                              gradient: appGradient,
                              borderRadius: BorderRadius.circular(16)),
                          child: const Icon(Icons.bloodtype,
                              color: Colors.white, size: 32),
                        ),
                        const SizedBox(height: 20),
                        const Text('OneAid',
                            style: TextStyle(
                                fontSize: 40,
                                fontWeight: FontWeight.w800,
                                color: AppColors.ink)),
                        const SizedBox(height: 6),
                        const Text(
                            'Blood donor and emergency\nassistance platform',
                            style: TextStyle(
                                fontSize: 20,
                                height: 1.3,
                                color: AppColors.muted)),
                        const SizedBox(height: 28),
                        _point(Icons.android, 'Android app built with Flutter'),
                        _point(Icons.translate, 'English and Bangla'),
                        _point(Icons.search, 'Donor search and blood requests'),
                        _point(Icons.admin_panel_settings_outlined,
                            'Admin panel with reports'),
                      ],
                    ),
                  ),
                  const SizedBox(width: 72),
                ],
                phone,
              ],
            ),
          ),
        ),
      );
    });
  }
}
