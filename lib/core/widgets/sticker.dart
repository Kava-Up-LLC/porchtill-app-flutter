import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';

/// The round price sticker: the owner's color with `#12` on it (DESIGN.md §1).
/// A darker 3 px crescent at the bottom stands in for `inset 0 -3 0 rgba(0,0,0,0.08)`.
class Sticker extends StatelessWidget {
  const Sticker({super.key, required this.color, this.label, this.size = 48, this.style, this.shadow = false});

  final Color color;
  final String? label;
  final double size;
  final TextStyle? style;
  final bool shadow;

  @override
  Widget build(BuildContext context) {
    final rim = Color.alphaBlend(const Color(0x14000000), color);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, boxShadow: shadow ? AppColors.shadow : null),
      child: ClipOval(
        child: Stack(
          children: [
            Positioned.fill(child: ColoredBox(color: rim)),
            Positioned(
              left: 0,
              right: 0,
              top: -3,
              height: size,
              child: DecoratedBox(
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
            ),
            if (label != null)
              Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: size * 0.08),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(label!, style: style ?? AppText.sticker(size), maxLines: 1),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// A plain colored circle with an initial: member avatars and summary rows.
class Avatar extends StatelessWidget {
  const Avatar({super.key, required this.color, required this.name, this.size = 30, this.ring = false});

  final Color color;
  final String name;
  final double size;

  /// A white ring, for avatars that overlap.
  final bool ring;

  @override
  Widget build(BuildContext context) {
    final initial = name.trim().isEmpty ? '?' : name.trim().characters.first.toUpperCase();
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: ring ? Border.all(color: AppColors.bg, width: 2) : null,
      ),
      child: Text(
        initial,
        style: AppText.body.copyWith(fontSize: size * 0.4, fontWeight: FontWeight.w700, height: 1),
      ),
    );
  }
}
