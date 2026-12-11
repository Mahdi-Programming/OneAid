import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../l10n/strings.dart';
import '../models/models.dart';

Widget _badge(String group) => Container(
      width: 50,
      height: 50,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.tint,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(group,
          style: const TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.w800,
              fontSize: 16)),
    );

Widget _pill(String text, Color color) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(28),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(text,
          style: TextStyle(
              color: color, fontSize: 12, fontWeight: FontWeight.w700)),
    );

Widget _card(Widget child) => Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
              color: Color(0x0F000000), blurRadius: 12, offset: Offset(0, 4))
        ],
      ),
      child: child,
    );

Widget _info(IconData icon, String text) => Padding(
      padding: const EdgeInsets.only(top: 3),
      child: Row(children: [
        Icon(icon, size: 14, color: AppColors.muted),
        const SizedBox(width: 5),
        Expanded(
          child: Text(text,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: AppColors.muted, fontSize: 13)),
        ),
      ]),
    );

class DonorCard extends StatelessWidget {
  final Donor donor;
  const DonorCard(this.donor, {super.key});

  @override
  Widget build(BuildContext context) {
    return _card(Row(children: [
      _badge(donor.bloodGroup),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(donor.name,
                style: const TextStyle(
                    fontWeight: FontWeight.w700, fontSize: 15)),
            _info(Icons.place_outlined, donor.location),
            if (donor.phone.isNotEmpty)
              _info(Icons.phone_outlined, donor.phone),
            _info(
                Icons.water_drop_outlined,
                context
                    .tr('last_donated')
                    .replaceAll('{d}', donor.lastDonation)),
          ],
        ),
      ),
      const SizedBox(width: 8),
      _pill(context.tr(donor.available ? 'available' : 'unavailable'),
          donor.available ? AppColors.success : AppColors.muted),
    ]));
  }
}

class RequestCard extends StatelessWidget {
  final BloodRequest request;
  const RequestCard(this.request, {super.key});

  Color get _statusColor {
    switch (request.status) {
      case 'Accepted':
      case 'Fulfilled':
        return AppColors.success;
      case 'Rejected':
        return AppColors.muted;
      default:
        return AppColors.warning;
    }
  }

  @override
  Widget build(BuildContext context) {
    final urgent = request.urgency == 'Urgent';
    final key = 'st_${request.status.toLowerCase()}';
    final translated = context.tr(key);
    final status = translated == key ? request.status : translated;
    return _card(Row(children: [
      _badge(request.bloodGroup),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(request.patient,
                style: const TextStyle(
                    fontWeight: FontWeight.w700, fontSize: 15)),
            _info(Icons.local_hospital_outlined, request.hospital),
            _info(Icons.place_outlined, request.location),
            _info(
                Icons.water_drop_outlined,
                context
                    .tr('units_needed')
                    .replaceAll('{n}', '${request.units}')),
          ],
        ),
      ),
      const SizedBox(width: 8),
      Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          _pill(context.tr(urgent ? 'urgent' : 'normal'),
              urgent ? AppColors.primary : AppColors.muted),
          const SizedBox(height: 6),
          _pill(status, _statusColor),
        ],
      ),
    ]));
  }
}
