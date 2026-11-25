import 'package:flutter/material.dart';

import '../../../app_services.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/alert_banner.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/text_input.dart';
import '../start_sale_controller.dart';

/// The small sheet before the sale exists (spec §7.3): "Your name" and "Sale name".
/// Answers true when the sale was created.
Future<bool?> showStartSaleSheet(BuildContext context, AppServices services) =>
    showAppSheet<bool>(context, (_) => _StartSaleSheet(services: services));

class _StartSaleSheet extends StatefulWidget {
  const _StartSaleSheet({required this.services});

  final AppServices services;

  @override
  State<_StartSaleSheet> createState() => _StartSaleSheetState();
}

class _StartSaleSheetState extends State<_StartSaleSheet> {
  late final _c = StartSaleController(session: widget.services.session);
  final _myName = TextEditingController();
  final _saleName = TextEditingController();

  @override
  void dispose() {
    _c.dispose();
    _myName.dispose();
    _saleName.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    if (await _c.start() && mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _c,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Start a sale', style: AppText.title.copyWith(fontSize: 26)),
          const SizedBox(height: 6),
          Text('You get a code to share with your family.', style: AppText.bodyRegular),
          const SizedBox(height: 20),
          if (_c.failure != null) ...[AlertBanner(failure: _c.failure!, onRetry: _start), const SizedBox(height: 16)],
          LabeledField(
            label: 'Your name',
            controller: _myName,
            hint: 'Mom',
            icon: Icons.person_outline_rounded,
            maxLength: 20,
            autofocus: true,
            capitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            onChanged: _c.setMyName,
          ),
          const SizedBox(height: 16),
          LabeledField(
            label: 'Sale name',
            controller: _saleName,
            hint: 'Saturday sale',
            icon: Icons.sell_outlined,
            maxLength: 30,
            textInputAction: TextInputAction.done,
            onChanged: _c.setSaleName,
            onSubmitted: (_) => _start(),
          ),
          const SizedBox(height: 24),
          PrimaryButton(label: 'Get a code', busy: _c.busy, onPressed: _c.canStart ? _start : null),
        ],
      ),
    );
  }
}
