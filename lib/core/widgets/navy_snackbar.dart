import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';

/// The navy snackbar (DESIGN.md §5): 56 high, radius 18, above the tab bar, 5 seconds.
/// "**#12 sold** · $15 added" with **Undo** in `yellow`.
void showNavySnackbar(
  BuildContext context, {
  required String bold,
  String? rest,
  VoidCallback? onUndo,
  bool aboveTabBar = true,
  double? bottom,
}) {
  final messenger = ScaffoldMessenger.of(context);
  final margin = (bottom ?? (aboveTabBar ? 22 + 68 + 12.0 : 16.0)) + MediaQuery.paddingOf(context).bottom;
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      duration: const Duration(seconds: 5),
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.navy,
      elevation: 0,
      margin: EdgeInsets.fromLTRB(20, 0, 20, margin),
      padding: const EdgeInsets.fromLTRB(18, 0, 8, 0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      content: SizedBox(
        height: 56,
        child: Row(
          children: [
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: bold,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    if (rest != null) TextSpan(text: ' · $rest'),
                  ],
                ),
                style: AppText.bodyRegular.copyWith(color: AppColors.surface, fontSize: 16),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (onUndo != null)
              TextButton.icon(
                onPressed: () {
                  messenger.hideCurrentSnackBar();
                  onUndo();
                },
                style: TextButton.styleFrom(
                  backgroundColor: AppColors.surface.withValues(alpha: 0.12),
                  foregroundColor: AppColors.yellow,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                ),
                icon: const Icon(Icons.undo_rounded, size: 20),
                label: Text('Undo', style: AppText.body.copyWith(color: AppColors.yellow, fontSize: 16)),
              ),
          ],
        ),
      ),
    ),
  );
}
