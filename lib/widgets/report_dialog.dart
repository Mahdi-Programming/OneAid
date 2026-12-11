import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../data/app_data.dart';
import '../l10n/strings.dart';
import '../models/models.dart';

const _reasons = {
  'rep_spam': 'Fake or spam',
  'rep_wrong': 'Wrong information',
  'rep_abuse': 'Abusive behaviour',
  'rep_other': 'Other',
};

/// Lets a user report a donor or request. The admin sees it in Reports.
Future<void> showReportDialog(BuildContext context,
    {required String type, required String name}) async {
  String? picked;
  final sent = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setS) => AlertDialog(
        title: Text(ctx.tr('rep_t')),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          for (final k in _reasons.keys)
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: Text(ctx.tr(k)),
              trailing: Icon(
                  picked == k ? Icons.check_circle : Icons.circle_outlined,
                  color: picked == k ? AppColors.primary : AppColors.border),
              onTap: () => setS(() => picked = k),
            ),
        ]),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(ctx.tr('cancel'))),
          FilledButton(
              onPressed: picked == null ? null : () => Navigator.pop(ctx, true),
              child: Text(ctx.tr('rep_send'))),
        ],
      ),
    ),
  );
  if (sent == true && picked != null && context.mounted) {
    AppData.instance
        .addReport(Report(type, name, _reasons[picked]!, DateTime.now()));
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(context.trr('rep_sent'))));
  }
}
