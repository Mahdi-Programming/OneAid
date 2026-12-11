import 'package:flutter/material.dart';
import '../core/theme.dart';
import 'common_widgets.dart';

/// Friendly empty state: soft circle, icon, message and optional action.
class FriendlyEmpty extends StatelessWidget {
  final IconData icon;
  final String title, text;
  final String? actionLabel;
  final VoidCallback? onAction;
  const FriendlyEmpty({
    super.key,
    required this.icon,
    required this.title,
    required this.text,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 130,
            height: 130,
            decoration: const BoxDecoration(
                color: AppColors.tint, shape: BoxShape.circle),
            child: Icon(icon, size: 56, color: AppColors.primary),
          ),
          const SizedBox(height: 20),
          Text(title,
              textAlign: TextAlign.center,
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          Text(text,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.muted, height: 1.4)),
          if (actionLabel != null) ...[
            const SizedBox(height: 20),
            SizedBox(
                width: 240,
                child: AppButton(label: actionLabel!, onPressed: onAction)),
          ],
        ]),
      ),
    );
  }
}
