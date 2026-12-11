import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
import '../l10n/strings.dart';
import '../state/app_settings.dart';

/// Minimum days between whole-blood donations used by the ring.
/// Confirm this against your local health authority before release.
const kDonationGapDays = 120;

class EligibilityCard extends StatelessWidget {
  const EligibilityCard({super.key});

  Future<void> _pick(BuildContext context, AppSettings s) async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: s.lastDonation ?? now,
      firstDate: DateTime(now.year - 3),
      lastDate: now,
    );
    if (d != null) s.setLastDonation(d);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppSettings>();
    final last = s.lastDonation;
    final days = last == null ? 0 : DateTime.now().difference(last).inDays;
    final eligible = last != null && days >= kDonationGapDays;
    final progress =
        last == null ? 0.0 : (days / kDonationGapDays).clamp(0.0, 1.0);
    final left = kDonationGapDays - days;
    final color = eligible ? AppColors.success : AppColors.primary;
    final message = last == null
        ? context.tr('elig_none')
        : eligible
            ? context.tr('elig_yes')
            : context.tr('elig_wait').replaceAll('{n}', '$left');

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
              color: Color(0x0F000000), blurRadius: 12, offset: Offset(0, 4))
        ],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          SizedBox(
            width: 84,
            height: 84,
            child: TweenAnimationBuilder<double>(
              key: ValueKey(progress),
              tween: Tween(begin: 0, end: progress),
              duration: const Duration(milliseconds: 900),
              curve: Curves.easeOutCubic,
              builder: (_, v, __) => Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox.expand(
                    child: CircularProgressIndicator(
                      value: v,
                      strokeWidth: 8,
                      strokeCap: StrokeCap.round,
                      backgroundColor: AppColors.border,
                      color: color,
                    ),
                  ),
                  Icon(
                    last == null
                        ? Icons.calendar_today
                        : eligible
                            ? Icons.check_circle
                            : Icons.hourglass_bottom,
                    color: color,
                    size: 30,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.tr('elig_t'),
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text(message,
                    style: const TextStyle(
                        color: AppColors.muted, height: 1.35)),
                const SizedBox(height: 4),
                InkWell(
                  onTap: () => _pick(context, s),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                        context.tr(last == null ? 'elig_set' : 'elig_change'),
                        style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700)),
                  ),
                ),
              ],
            ),
          ),
        ]),
        const SizedBox(height: 10),
        Text(context.tr('elig_note'),
            style: const TextStyle(color: AppColors.muted, fontSize: 11.5)),
      ]),
    );
  }
}
