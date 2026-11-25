import 'package:flutter/painting.dart';

import '../../../core/theme/app_colors.dart';

/// Whose item it is: a name and a sticker color. Owners don't need a phone (spec §2 rule 3).
class Owner {
  const Owner({required this.id, required this.name, required this.colorHex});

  factory Owner.fromJson(Map<String, dynamic> j) =>
      Owner(id: j['id'] as String, name: j['name'] as String, colorHex: j['color'] as String);

  final String id;
  final String name;
  final String colorHex;

  Color get color => AppColors.fromHex(colorHex);
}

/// The sticker colors nobody in [owners] has yet, in DESIGN.md order. The first is preselected.
List<String> freeColors(List<Owner> owners) {
  final taken = owners.map((o) => o.colorHex.toUpperCase()).toSet();
  return AppColors.stickerHex.where((c) => !taken.contains(c)).toList();
}
