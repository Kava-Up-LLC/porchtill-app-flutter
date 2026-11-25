import 'package:flutter/material.dart';

import 'app_colors.dart';

/// The type scale of DESIGN.md §3. Rubik everywhere, tabular figures for every number.
abstract final class AppText {
  static const family = 'Rubik';
  static const _tabular = [FontFeature.tabularFigures()];

  static const display = TextStyle(
    fontFamily: family,
    fontSize: 32,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.5,
    height: 1.15,
    color: AppColors.ink,
    fontFeatures: _tabular,
  );
  static const money = TextStyle(
    fontFamily: family,
    fontSize: 44,
    fontWeight: FontWeight.w700,
    letterSpacing: -1,
    height: 1.1,
    color: AppColors.yellow,
    fontFeatures: _tabular,
  );
  static const code = TextStyle(
    fontFamily: family,
    fontSize: 46,
    fontWeight: FontWeight.w700,
    letterSpacing: 6,
    height: 1.1,
    color: AppColors.ink,
    fontFeatures: _tabular,
  );
  static const title = TextStyle(
    fontFamily: family,
    fontSize: 22,
    fontWeight: FontWeight.w700,
    height: 1.2,
    color: AppColors.ink,
    fontFeatures: _tabular,
  );
  static const navTitle = TextStyle(
    fontFamily: family,
    fontSize: 19,
    fontWeight: FontWeight.w700,
    color: AppColors.ink,
    fontFeatures: _tabular,
  );
  static const body = TextStyle(
    fontFamily: family,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 1.25,
    color: AppColors.ink,
    fontFeatures: _tabular,
  );
  static const bodyRegular = TextStyle(
    fontFamily: family,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.45,
    color: AppColors.muted,
    fontFeatures: _tabular,
  );
  static const small = TextStyle(
    fontFamily: family,
    fontSize: 13,
    fontWeight: FontWeight.w500,
    height: 1.3,
    color: AppColors.muted,
    fontFeatures: _tabular,
  );
  static const label = TextStyle(
    fontFamily: family,
    fontSize: 15,
    fontWeight: FontWeight.w600,
    color: AppColors.ink,
    fontFeatures: _tabular,
  );
  static const button = TextStyle(
    fontFamily: family,
    fontSize: 17,
    fontWeight: FontWeight.w600,
    color: AppColors.surface,
    fontFeatures: _tabular,
  );

  /// `#12` inside a sticker: 34% of the sticker size, bold.
  static TextStyle sticker(double size) => TextStyle(
    fontFamily: family,
    fontSize: size * 0.34,
    fontWeight: FontWeight.w700,
    height: 1,
    color: AppColors.ink,
    fontFeatures: _tabular,
  );
}
