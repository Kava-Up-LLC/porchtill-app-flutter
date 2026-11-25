import 'package:flutter/material.dart';

/// The color tokens of DESIGN.md §2. Views never hard-code a color: they read it from here.
abstract final class AppColors {
  static const bg = Color(0xFFEEF0F2);
  static const surface = Color(0xFFFFFFFF);
  static const ink = Color(0xFF14161A);
  static const muted = Color(0xFF5B616B);
  static const line = Color(0xFFDDE1E6);
  static const orange = Color(0xFFC2410C);
  static const orangeText = Color(0xFF9A3412);
  static const orangeTint = Color(0xFFFCEBDD);
  static const navy = Color(0xFF1E2A4A);
  static const navyText = Color(0xFFC9D1E6);
  static const yellow = Color(0xFFF6C445);
  static const live = Color(0xFF5EE6A0);
  static const ok = Color(0xFF1F7A4D);
  static const okTint = Color(0xFFE3F2EA);

  /// Skeleton blocks while a screen loads or has no connection.
  static const skeleton = Color(0xFFE1E4E9);

  /// The dimmed backdrop behind sheets: rgba(20,22,26,.5).
  static const backdrop = Color(0x8014161A);

  /// The owner sticker colors, in the order new owners get them. Text on them is [ink].
  static const stickers = <Color>[
    Color(0xFFF28AB2), // pink
    Color(0xFF6AA5F2), // blue
    Color(0xFFF6C445), // yellow
    Color(0xFF6ECF97), // green
    Color(0xFFB79AF2), // purple
    Color(0xFFF5A25D), // orange
    Color(0xFF5CC8C8), // teal
  ];

  /// The same colors as the cloud stores them.
  static const stickerHex = <String>['#F28AB2', '#6AA5F2', '#F6C445', '#6ECF97', '#B79AF2', '#F5A25D', '#5CC8C8'];

  /// A sticker before an owner is picked.
  static const noOwner = line;

  /// The one shadow for cards and floating things: 0 6 20 rgba(20,22,26,0.06).
  static const shadow = <BoxShadow>[BoxShadow(color: Color(0x0F14161A), offset: Offset(0, 6), blurRadius: 20)];

  /// '#F28AB2' → Color. Anything unreadable falls back to [noOwner].
  static Color fromHex(String? hex) {
    final h = (hex ?? '').replaceFirst('#', '');
    final v = int.tryParse(h, radix: 16);
    if (h.length != 6 || v == null) return noOwner;
    return Color(0xFF000000 | v);
  }
}
