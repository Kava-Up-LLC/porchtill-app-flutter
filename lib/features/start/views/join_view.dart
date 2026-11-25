import 'package:flutter/material.dart';

import '../../../app.dart';
import '../../../app_services.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/alert_banner.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/code_boxes.dart';
import '../../../core/widgets/nav_bar.dart';
import '../../../core/widgets/text_input.dart';
import '../join_controller.dart';

/// Join a sale (design/screens/02).
class JoinView extends StatefulWidget {
  const JoinView({super.key, required this.services});

  final AppServices services;

  @override
  State<JoinView> createState() => _JoinViewState();
}

class _JoinViewState extends State<JoinView> {
  late final _c = JoinController(
    sales: widget.services.sales,
    session: widget.services.session,
    analytics: widget.services.analytics,
  );
  final _code = TextEditingController();
  final _codeFocus = FocusNode();
  final _name = TextEditingController();

  @override
  void dispose() {
    _c.dispose();
    _code.dispose();
    _codeFocus.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _join() async {
    if (!await _c.join() || !mounted) return;
    Navigator.of(
      context,
    ).pushAndRemoveUntil(MaterialPageRoute<void>(builder: (_) => HomeShell(services: widget.services)), (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _c,
          builder: (context, _) => Column(
            children: [
              const NavBar(title: 'Join a sale'),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                  children: [
                    Text(
                      'Type the code from the phone that started the sale.',
                      textAlign: TextAlign.center,
                      style: AppText.bodyRegular.copyWith(fontSize: 17),
                    ),
                    const SizedBox(height: 22),
                    CodeBoxes(controller: _code, focusNode: _codeFocus, onChanged: _c.setCode),
                    if (_c.peekState == PeekState.notFound) ...[
                      const SizedBox(height: 12),
                      Text(
                        'No sale with that code.',
                        textAlign: TextAlign.center,
                        style: AppText.label.copyWith(color: AppColors.orangeText),
                      ),
                    ],
                    const SizedBox(height: 24),
                    LabeledField(
                      label: 'Your name',
                      controller: _name,
                      hint: 'Leo',
                      icon: Icons.person_outline_rounded,
                      maxLength: 20,
                      capitalization: TextCapitalization.words,
                      onChanged: _c.setName,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _join(),
                    ),
                    const SizedBox(height: 18),
                    if (_c.failure != null)
                      AlertBanner(failure: _c.failure!, onRetry: _c.peekState == PeekState.found ? _join : _c.lookUp)
                    else if (_c.peekState == PeekState.looking)
                      const _SaleCardSkeleton()
                    else if (_c.peekState == PeekState.found)
                      _SaleCard(
                        name: _c.peek!.name,
                        line: [
                          if (_c.peek!.startedBy != null) 'Started by ${_c.peek!.startedBy}',
                          '${_c.peek!.members} ${_c.peek!.members == 1 ? 'person' : 'people'}',
                          '${_c.peek!.items} ${_c.peek!.items == 1 ? 'item' : 'items'}',
                        ].join(' • '),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                child: PrimaryButton(label: 'Join sale', busy: _c.busy, onPressed: _c.canJoin ? _join : null),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SaleCard extends StatelessWidget {
  const _SaleCard({required this.name, required this.line});

  final String name;
  final String line;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppColors.shadow,
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: AppColors.orangeTint, borderRadius: BorderRadius.circular(12)),
            child: const Icon(Icons.sell_outlined, size: 20, color: AppColors.orangeText),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: AppText.body.copyWith(fontSize: 17, fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(line, style: AppText.small.copyWith(fontSize: 14)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SaleCardSkeleton extends StatelessWidget {
  const _SaleCardSkeleton();

  @override
  Widget build(BuildContext context) => const Skeleton(height: 72, radius: 24);
}
