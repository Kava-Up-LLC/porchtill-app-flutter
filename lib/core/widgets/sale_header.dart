import 'package:flutter/material.dart';

import '../sale_code.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import 'dashed_border.dart';
import 'sticker.dart';

/// One member avatar: a name and its color.
typedef MemberDot = ({String name, Color color});

/// The top of Items: sale name, code chip (tap = copy) and the overlapping member avatars.
/// Long-pressing the name is the hidden test crash (spec §10).
class SaleHeader extends StatelessWidget {
  const SaleHeader({
    super.key,
    required this.name,
    required this.code,
    required this.members,
    required this.onCopyCode,
    required this.onLongPressName,
  });

  final String name;
  final String code;
  final List<MemberDot> members;
  final VoidCallback onCopyCode;
  final VoidCallback onLongPressName;

  @override
  Widget build(BuildContext context) {
    final shown = members.take(4).toList();
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onLongPress: onLongPressName,
                  child: Text(name, style: AppText.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
                const SizedBox(height: 8),
                if (code.isNotEmpty) CodeChip(code: code, onTap: onCopyCode),
              ],
            ),
          ),
          if (shown.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: SizedBox(
                width: 30.0 + (shown.length - 1) * 22,
                height: 30,
                child: Stack(
                  children: [
                    for (var i = 0; i < shown.length; i++)
                      Positioned(
                        left: i * 22.0,
                        child: Avatar(name: shown[i].name, color: shown[i].color, size: 30, ring: true),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// "R7K 2Q9 ⧉" in a dashed white pill.
class CodeChip extends StatelessWidget {
  const CodeChip({super.key, required this.code, required this.onTap});

  final String code;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Copy code ${SaleCode.format(code)}',
      child: GestureDetector(
        onTap: onTap,
        child: DashedBorder(
          child: Container(
            height: 30,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: const ShapeDecoration(color: AppColors.surface, shape: StadiumBorder()),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  SaleCode.format(code),
                  style: AppText.label.copyWith(fontWeight: FontWeight.w700, letterSpacing: 1.5),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.content_copy_rounded, size: 14, color: AppColors.muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
