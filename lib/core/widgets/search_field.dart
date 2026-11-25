import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';

/// The white 48 search field, "Search by # or name". While typing it gets a 2 px `ink` border
/// and shows how many results (design/screens/08).
class SearchField extends StatelessWidget {
  const SearchField({super.key, required this.controller, required this.onChanged, this.results, this.focusNode});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final FocusNode? focusNode;

  /// Shown on the right while there is a query.
  final int? results;

  @override
  Widget build(BuildContext context) {
    final active = controller.text.isNotEmpty;
    return Container(
      height: active ? 56 : 48,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: active ? Border.all(color: AppColors.ink, width: 2) : null,
        boxShadow: active ? null : AppColors.shadow,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Icon(Icons.search_rounded, size: 22, color: active ? AppColors.ink : AppColors.muted),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              onChanged: onChanged,
              textInputAction: TextInputAction.search,
              style: AppText.body.copyWith(fontSize: 17),
              decoration: InputDecoration(
                isCollapsed: true,
                border: InputBorder.none,
                hintText: 'Search by # or name',
                hintStyle: AppText.bodyRegular.copyWith(fontSize: 16, height: 1.2),
              ),
            ),
          ),
          if (active && results != null)
            Text('$results ${results == 1 ? 'result' : 'results'}', style: AppText.small.copyWith(fontSize: 14)),
          if (active)
            IconButton(
              tooltip: 'Clear search',
              visualDensity: VisualDensity.compact,
              onPressed: () {
                controller.clear();
                onChanged('');
              },
              icon: const Icon(Icons.close_rounded, size: 18, color: AppColors.muted),
            ),
        ],
      ),
    );
  }
}
