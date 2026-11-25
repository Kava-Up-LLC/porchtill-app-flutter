import 'package:flutter/material.dart';

import 'app_services.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/floating_tab_bar.dart';
import 'features/items/views/items_view.dart';
import 'features/items/views/new_item_view.dart';
import 'features/start/views/start_view.dart';
import 'features/summary/views/summary_view.dart';

class App extends StatelessWidget {
  const App({super.key, required this.services});

  final AppServices services;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Porchtill',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      // The phone remembers its sale (F1): straight back into it.
      home: services.session.hasSale ? HomeShell(services: services) : StartView(services: services),
    );
  }
}

/// Items and Summary under the floating tab bar; the `+` opens New item.
///
/// Only the tab on screen is built, so only it refreshes every 5 seconds.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.services});

  final AppServices services;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  final _tab = ValueNotifier(AppTab.items);

  /// Bumped when New item closes, so the tab on screen reads again right away.
  final _revision = ValueNotifier(0);

  @override
  void dispose() {
    _tab.dispose();
    _revision.dispose();
    super.dispose();
  }

  Future<void> _newItem() async {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => NewItemView(services: widget.services)));
    _revision.value++;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: ListenableBuilder(
        listenable: Listenable.merge([_tab, _revision]),
        builder: (context, _) => Stack(
          children: [
            Positioned.fill(
              child: switch (_tab.value) {
                AppTab.items => ItemsView(
                  key: ValueKey('items-${_revision.value}'),
                  services: widget.services,
                  onAddItem: _newItem,
                ),
                AppTab.summary => SummaryView(key: ValueKey('summary-${_revision.value}'), services: widget.services),
              },
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: FloatingTabBar(
                current: _tab.value,
                onSelect: (t) {
                  ScaffoldMessenger.of(context).hideCurrentSnackBar();
                  _tab.value = t;
                },
                onNewItem: _newItem,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
