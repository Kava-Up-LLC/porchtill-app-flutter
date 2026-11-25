import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';

/// A label above a white 56 input, radius 18. Focused = 2 px `ink` border (design/screens/04, 06).
class LabeledField extends StatelessWidget {
  const LabeledField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.icon,
    this.prefix,
    this.keyboardType,
    this.maxLength,
    this.onChanged,
    this.autofocus = false,
    this.textInputAction,
    this.onSubmitted,
    this.bold = false,
    this.capitalization = TextCapitalization.sentences,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final IconData? icon;
  final String? prefix;
  final TextInputType? keyboardType;
  final int? maxLength;
  final ValueChanged<String>? onChanged;
  final bool autofocus;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;
  final bool bold;
  final TextCapitalization capitalization;

  @override
  Widget build(BuildContext context) {
    final style = bold
        ? AppText.title.copyWith(fontSize: 24)
        : AppText.body.copyWith(fontSize: 17, fontWeight: FontWeight.w500);
    final border = OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppText.label.copyWith(fontSize: 15)),
        const SizedBox(height: 10),
        DecoratedBox(
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(18), boxShadow: AppColors.shadow),
          child: TextField(
            controller: controller,
            autofocus: autofocus,
            keyboardType: keyboardType,
            maxLength: maxLength,
            onChanged: onChanged,
            onSubmitted: onSubmitted,
            textInputAction: textInputAction,
            textCapitalization: capitalization,
            style: style,
            decoration: InputDecoration(
              filled: true,
              fillColor: AppColors.surface,
              counterText: '',
              hintText: hint,
              hintStyle: AppText.bodyRegular.copyWith(fontSize: 17),
              prefixIcon: icon == null ? null : Icon(icon, color: AppColors.muted, size: 22),
              prefixText: prefix,
              prefixStyle: style,
              contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 17),
              border: border,
              enabledBorder: border,
              focusedBorder: border.copyWith(borderSide: const BorderSide(color: AppColors.ink, width: 2)),
            ),
          ),
        ),
      ],
    );
  }
}
