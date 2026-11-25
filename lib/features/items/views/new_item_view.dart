import 'package:flutter/material.dart';

import '../../../app_services.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/alert_banner.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/nav_bar.dart';
import '../../../core/widgets/navy_snackbar.dart';
import '../../../core/widgets/owner_chip.dart';
import '../../../core/widgets/sticker.dart';
import '../../../core/widgets/text_input.dart';
import '../../owners/add_owner_sheet.dart';
import '../new_item_controller.dart';

/// New item (design/screens/06): the sticker with the next number in the owner's color, what it
/// is, the price and whose it is. After saving it stays open for the next one.
class NewItemView extends StatefulWidget {
  const NewItemView({super.key, required this.services});

  final AppServices services;

  @override
  State<NewItemView> createState() => _NewItemViewState();
}

class _NewItemViewState extends State<NewItemView> {
  late final _c = NewItemController(
    repository: widget.services.items,
    session: widget.services.session,
    analytics: widget.services.analytics,
  );
  final _title = TextEditingController();
  final _price = TextEditingController();
  final _titleFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _c.load();
  }

  @override
  void dispose() {
    _c.dispose();
    _title.dispose();
    _price.dispose();
    _titleFocus.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final item = await _c.save();
    if (item == null || !mounted) return;
    _title.clear();
    _price.clear();
    _titleFocus.requestFocus();
    showNavySnackbar(context, bold: 'Added #${item.number}', rest: item.title, bottom: 56 + 24);
  }

  Future<void> _addOwner() async {
    final name = await showAddOwnerSheet(context, widget.services);
    if (name == null) return;
    final added = widget.services.session.owners.where((o) => o.name == name).firstOrNull;
    if (added != null) _c.selectOwner(added.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: Listenable.merge([_c, widget.services.session]),
          builder: (context, _) {
            final number = _c.nextNumber;
            final tag = number == null ? '#' : '#$number';
            return Column(
              children: [
                const NavBar(title: 'New item'),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                    children: [
                      if (_c.failure != null) ...[
                        AlertBanner(failure: _c.failure!, onRetry: _c.loaded ? _save : _c.load),
                        const SizedBox(height: 16),
                      ],
                      Center(
                        child: Sticker(
                          color: _c.owner?.color ?? AppColors.noOwner,
                          label: tag,
                          size: 120,
                          shadow: true,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text.rich(
                        TextSpan(
                          children: [
                            const TextSpan(text: 'Write '),
                            TextSpan(
                              text: tag,
                              style: const TextStyle(color: AppColors.ink, fontWeight: FontWeight.w700),
                            ),
                            const TextSpan(text: ' on the sticker'),
                          ],
                        ),
                        textAlign: TextAlign.center,
                        style: AppText.bodyRegular.copyWith(fontSize: 15),
                      ),
                      const SizedBox(height: 18),
                      LabeledField(
                        label: 'What is it?',
                        controller: _title,
                        hint: 'Green armchair',
                        maxLength: 40,
                        onChanged: _c.setTitle,
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: 18),
                      LabeledField(
                        label: 'Price',
                        controller: _price,
                        hint: '0',
                        prefix: r'$',
                        bold: true,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        onChanged: _c.setPrice,
                        textInputAction: TextInputAction.done,
                      ),
                      if (_price.text.isNotEmpty && !_c.draft.priceOk) ...[
                        const SizedBox(height: 6),
                        Text(
                          r'Use a price from $0.01 to $99,999.99.',
                          style: AppText.small.copyWith(color: AppColors.orangeText),
                        ),
                      ],
                      const SizedBox(height: 18),
                      Text('Whose is it?', style: AppText.label.copyWith(fontSize: 15)),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 12,
                        children: [
                          for (final o in _c.owners)
                            OwnerChip(
                              name: o.name,
                              color: o.color,
                              selected: o.id == _c.draft.ownerId,
                              onTap: () => _c.selectOwner(o.id),
                            ),
                          if (widget.services.session.canAddOwner) AddChip(label: 'Add', onTap: _addOwner),
                        ],
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                  child: PrimaryButton(
                    label: number == null ? 'Add item' : 'Add item #$number',
                    busy: _c.busy,
                    onPressed: _c.canSave ? _save : null,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
