import 'package:flutter/material.dart';

import '../../app_services.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';
import '../../core/widgets/alert_banner.dart';
import '../../core/widgets/app_sheet.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/text_input.dart';
import 'add_owner_controller.dart';

/// Add owner (design/screens/04). Answers the new owner's name when one was added.
Future<String?> showAddOwnerSheet(BuildContext context, AppServices services) =>
    showAppSheet<String>(context, (_) => _AddOwnerSheet(services: services));

class _AddOwnerSheet extends StatefulWidget {
  const _AddOwnerSheet({required this.services});

  final AppServices services;

  @override
  State<_AddOwnerSheet> createState() => _AddOwnerSheetState();
}

class _AddOwnerSheetState extends State<_AddOwnerSheet> {
  late final _c = AddOwnerController(
    repository: widget.services.owners,
    session: widget.services.session,
    analytics: widget.services.analytics,
  );
  final _name = TextEditingController();

  @override
  void dispose() {
    _c.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    if (await _c.add() && mounted) Navigator.of(context).pop(_c.cleanName);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _c,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Add owner', style: AppText.title.copyWith(fontSize: 26)),
          const SizedBox(height: 6),
          Text('Someone with things to sell. They don’t need a phone.', style: AppText.bodyRegular),
          const SizedBox(height: 20),
          if (_c.failure != null) ...[AlertBanner(failure: _c.failure!, onRetry: _add), const SizedBox(height: 16)],
          LabeledField(
            label: 'Name',
            controller: _name,
            hint: 'Grandma',
            maxLength: 20,
            autofocus: true,
            capitalization: TextCapitalization.words,
            onChanged: _c.setName,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _add(),
          ),
          if (_c.error != null) ...[
            const SizedBox(height: 8),
            Text(_c.error!, style: AppText.label.copyWith(color: AppColors.orangeText)),
          ],
          const SizedBox(height: 20),
          Text('Sticker color', style: AppText.label.copyWith(fontSize: 15)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 14,
            runSpacing: 12,
            children: [
              for (final hex in _c.colors)
                _ColorDot(color: AppColors.fromHex(hex), selected: hex == _c.colorHex, onTap: () => _c.pickColor(hex)),
            ],
          ),
          const SizedBox(height: 24),
          PrimaryButton(
            label: _c.cleanName.isEmpty ? 'Add owner' : 'Add ${_c.cleanName}',
            busy: _c.busy,
            onPressed: _c.canSave ? _add : null,
          ),
        ],
      ),
    );
  }
}

class _ColorDot extends StatelessWidget {
  const _ColorDot({required this.color, required this.selected, required this.onTap});

  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      label: 'Sticker color',
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 56,
          height: 56,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: selected ? AppColors.ink : Colors.transparent, width: 2),
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
        ),
      ),
    );
  }
}
