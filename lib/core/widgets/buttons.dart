import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';

/// The 56-high full-width button. Orange by default (primary actions only); `ink` for
/// "Got it". Shows a small spinner and stays disabled while [busy] (spec §7.4).
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.busy = false,
    this.color = AppColors.orange,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool busy;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !busy;
    return SizedBox(
      height: 56,
      width: double.infinity,
      child: FilledButton(
        onPressed: enabled ? onPressed : null,
        style: FilledButton.styleFrom(
          backgroundColor: color,
          disabledBackgroundColor: color.withValues(alpha: busy ? 1 : 0.4),
          foregroundColor: AppColors.surface,
          disabledForegroundColor: AppColors.surface,
          shape: const StadiumBorder(),
          textStyle: AppText.button,
        ),
        child: busy
            ? const SizedBox.square(
                dimension: 22,
                child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColors.surface),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[Icon(icon, size: 22), const SizedBox(width: 10)],
                  Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
                ],
              ),
      ),
    );
  }
}

/// The 56-high outlined button: "Join with a code" (ink) and "Undo sale" (orange).
class OutlineButtonWide extends StatelessWidget {
  const OutlineButtonWide({
    super.key,
    required this.label,
    required this.onPressed,
    this.color = AppColors.ink,
    this.textColor,
    this.icon,
    this.busy = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final Color color;
  final Color? textColor;
  final IconData? icon;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final fg = textColor ?? color;
    return SizedBox(
      height: 56,
      width: double.infinity,
      child: OutlinedButton(
        onPressed: busy ? null : onPressed,
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: color, width: 2),
          foregroundColor: fg,
          disabledForegroundColor: fg,
          shape: const StadiumBorder(),
          textStyle: AppText.button,
        ),
        child: busy
            ? SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: fg))
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[Icon(icon, size: 22), const SizedBox(width: 10)],
                  Text(label, style: AppText.button.copyWith(color: fg)),
                ],
              ),
      ),
    );
  }
}

/// A compact pill: Copy / Share, Retry, "+ Add item".
class PillButton extends StatelessWidget {
  const PillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.background = AppColors.orange,
    this.foreground = AppColors.surface,
    this.outline,
    this.height = 44,
    this.fontSize = 16,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color background;
  final Color foreground;
  final Color? outline;
  final double height;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          backgroundColor: background,
          foregroundColor: foreground,
          padding: EdgeInsets.symmetric(horizontal: height * 0.45),
          shape: StadiumBorder(side: outline == null ? BorderSide.none : BorderSide(color: outline!, width: 1.5)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[Icon(icon, size: 20), const SizedBox(width: 8)],
            Text(
              label,
              style: AppText.button.copyWith(color: foreground, fontSize: fontSize),
            ),
          ],
        ),
      ),
    );
  }
}

/// The 44 white round back button with the card shadow.
class RoundIconButton extends StatelessWidget {
  const RoundIconButton({super.key, required this.icon, required this.onPressed, this.tooltip});

  final IconData icon;
  final VoidCallback onPressed;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: const BoxDecoration(color: AppColors.surface, shape: BoxShape.circle, boxShadow: AppColors.shadow),
      child: IconButton(
        onPressed: onPressed,
        tooltip: tooltip,
        icon: Icon(icon, size: 20, color: AppColors.ink),
      ),
    );
  }
}
