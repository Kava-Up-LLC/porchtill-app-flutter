import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';

/// The two tabs. The `+` in the middle is not a tab: it opens New item.
enum AppTab { items, summary }

const newItemButtonKey = Key('tab_new_item');

/// The floating white pill (DESIGN.md §5): left/right 40, bottom 22 + safe area, height 68.
/// Active = `ink` pill with icon + label; inactive = 46 circle; middle = 52 `orange` `+`.
class FloatingTabBar extends StatelessWidget {
  const FloatingTabBar({super.key, required this.current, required this.onSelect, required this.onNewItem});

  final AppTab current;
  final ValueChanged<AppTab> onSelect;
  final VoidCallback onNewItem;

  /// How much a scrolling list must leave free at the bottom (DESIGN.md §4).
  static const bottomSpace = 110.0;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: 40, right: 40, bottom: 22 + MediaQuery.paddingOf(context).bottom),
      child: Container(
        height: 68,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(34),
          boxShadow: AppColors.shadow,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _Slot(tab: AppTab.items, icon: Icons.list_rounded, label: 'Items', current: current, onSelect: onSelect),
            _PlusButton(onPressed: onNewItem),
            _Slot(
              tab: AppTab.summary,
              icon: Icons.pie_chart_outline_rounded,
              label: 'Summary',
              current: current,
              onSelect: onSelect,
            ),
          ],
        ),
      ),
    );
  }
}

class _Slot extends StatelessWidget {
  const _Slot({
    required this.tab,
    required this.icon,
    required this.label,
    required this.current,
    required this.onSelect,
  });

  final AppTab tab;
  final IconData icon;
  final String label;
  final AppTab current;
  final ValueChanged<AppTab> onSelect;

  @override
  Widget build(BuildContext context) {
    final active = tab == current;
    return Semantics(
      label: label,
      selected: active,
      button: true,
      child: GestureDetector(
        onTap: () => onSelect(tab),
        behavior: HitTestBehavior.opaque,
        child: Container(
          height: active ? 48 : 46,
          width: active ? null : 46,
          padding: active ? const EdgeInsets.symmetric(horizontal: 18) : EdgeInsets.zero,
          decoration: active
              ? const ShapeDecoration(color: AppColors.ink, shape: StadiumBorder())
              : BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.line, width: 1.5),
                ),
          child: active
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 22, color: AppColors.surface),
                    const SizedBox(width: 10),
                    Text(label, style: AppText.body.copyWith(color: AppColors.surface, fontSize: 16)),
                  ],
                )
              : Icon(icon, size: 22, color: AppColors.muted),
        ),
      ),
    );
  }
}

class _PlusButton extends StatelessWidget {
  const _PlusButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'New item',
      button: true,
      child: Material(
        key: newItemButtonKey,
        color: AppColors.orange,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: const SizedBox(
            width: 52,
            height: 52,
            child: Icon(Icons.add_rounded, size: 28, color: AppColors.surface),
          ),
        ),
      ),
    );
  }
}
