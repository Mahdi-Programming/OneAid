import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/theme.dart';

/// Draws an ECG / heartbeat line. [progress] 0..1 reveals it left to right.
class HeartbeatPainter extends CustomPainter {
  final double progress;
  final Color color;
  const HeartbeatPainter(this.progress, {this.color = AppColors.primary});

  static const _pts = [
    Offset(0, 0), Offset(.30, 0), Offset(.36, -.25), Offset(.42, .25),
    Offset(.48, -1), Offset(.55, .9), Offset(.62, 0), Offset(.70, 0),
    Offset(.75, -.3), Offset(.80, 0), Offset(1, 0),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final mid = size.height / 2;
    final path = Path()..moveTo(0, mid);
    for (final p in _pts.skip(1)) {
      path.lineTo(p.dx * size.width, mid + p.dy * mid * .9);
    }
    final metric = path.computeMetrics().first;
    canvas.drawPath(
      metric.extractPath(0, metric.length * progress.clamp(0.0, 1.0)),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(HeartbeatPainter old) => old.progress != progress;
}

/// Soft circle with a drop that beats and sends out a ripple.
class PulsingDrop extends StatefulWidget {
  final double size;
  const PulsingDrop({super.key, this.size = 200});
  @override
  State<PulsingDrop> createState() => _PulsingDropState();
}

class _PulsingDropState extends State<PulsingDrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1600))
    ..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.size;
    return SizedBox(
      width: s * 1.3,
      height: s * 1.3,
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, __) {
          final t = _c.value;
          return Stack(alignment: Alignment.center, children: [
            Opacity(
              opacity: (1 - t) * .5,
              child: Transform.scale(
                scale: 1 + .3 * t,
                child: Container(
                    width: s,
                    height: s,
                    decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: AppColors.primary.withAlpha(90),
                            width: 2))),
              ),
            ),
            Container(
                width: s,
                height: s,
                decoration: const BoxDecoration(
                    color: AppColors.tint, shape: BoxShape.circle)),
            Transform.scale(
              scale: 1 + .07 * math.sin(math.pi * t),
              child: Icon(Icons.bloodtype,
                  size: s * .5, color: AppColors.primary),
            ),
          ]);
        },
      ),
    );
  }
}

/// Onboarding illustration, composed from shapes and icons. [index] 0..2.
class OnboardArt extends StatelessWidget {
  final int index;
  const OnboardArt(this.index, {super.key});

  static const _main = [Icons.search, Icons.edit_note, Icons.favorite];
  static const _sat = [
    [Icons.person, Icons.bloodtype, Icons.location_on],
    [Icons.local_hospital, Icons.check_circle, Icons.timer],
    [Icons.volunteer_activism, Icons.groups, Icons.star],
  ];
  static const _spots = [
    Alignment(-.9, -.55),
    Alignment(.95, -.1),
    Alignment(-.55, .85),
  ];

  Widget _chip(IconData icon, double s, {bool solid = false}) => Container(
        width: s,
        height: s,
        decoration: BoxDecoration(
          color: solid ? AppColors.primary : Colors.white,
          shape: BoxShape.circle,
          boxShadow: const [
            BoxShadow(
                color: Color(0x1A000000), blurRadius: 14, offset: Offset(0, 5))
          ],
        ),
        child: Icon(icon,
            size: s * .5, color: solid ? Colors.white : AppColors.primary),
      );

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      key: ValueKey(index),
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutBack,
      builder: (_, v, __) => Opacity(
        opacity: v.clamp(0.0, 1.0),
        child: Transform.scale(
          scale: .6 + .4 * v,
          child: SizedBox(
            width: 280,
            height: 280,
            child: Stack(alignment: Alignment.center, children: [
              Container(
                  width: 240,
                  height: 240,
                  decoration: const BoxDecoration(
                      color: AppColors.tint, shape: BoxShape.circle)),
              _chip(_main[index], 124, solid: true),
              for (var i = 0; i < 3; i++)
                Align(
                    alignment: _spots[i],
                    child: _chip(_sat[index][i], 54)),
            ]),
          ),
        ),
      ),
    );
  }
}
