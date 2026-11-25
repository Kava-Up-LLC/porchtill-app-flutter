import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:porchtill_app/app.dart';
import 'package:porchtill_app/core/widgets/floating_tab_bar.dart';

import 'fakes.dart';

Future<void> pumpApp(WidgetTester tester, FakeCloud cloud, {bool inSale = true}) async {
  tester.view.physicalSize = const Size(390 * 3, 844 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(App(services: fakeServices(cloud, inSale: inSale)));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

/// Leaves the 5-second refresh timers behind cleanly.
Future<void> leave(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 6));
}

void main() {
  testWidgets('no sale yet: Start with both buttons', (tester) async {
    await pumpApp(tester, FakeCloud(), inSale: false);
    expect(find.text('Run your garage sale together'), findsOneWidget);
    expect(find.text('Start a sale'), findsOneWidget);
    expect(find.text('Join with a code'), findsOneWidget);
  });

  testWidgets('start a sale: name sheet, then the code and Add owner', (tester) async {
    await pumpApp(tester, FakeCloud(), inSale: false);
    await tester.tap(find.text('Start a sale'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Mom');
    await tester.enterText(find.byType(TextField).at(1), 'Saturday sale');
    await tester.pump();
    await tester.tap(find.text('Get a code'));
    await tester.pumpAndSettle();
    expect(find.text('R7K 2Q9'), findsOneWidget);
    expect(find.text('+ Add owner'), findsOneWidget);
    expect(find.text('Start adding items'), findsOneWidget);
    await leave(tester);
  });

  testWidgets('join: the code finds the sale card; a wrong code says so', (tester) async {
    await pumpApp(tester, FakeCloud(), inSale: false);
    await tester.tap(find.text('Join with a code'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'zzz222');
    await tester.pumpAndSettle();
    expect(find.text('No sale with that code.'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'r7k 2q9');
    await tester.pumpAndSettle();
    expect(find.text('Saturday sale'), findsOneWidget);
    expect(find.text('Started by Mom • 3 people • 96 items'), findsOneWidget);
    final join = tester.widget<FilledButton>(
      find.ancestor(of: find.text('Join sale'), matching: find.byType(FilledButton)),
    );
    expect(join.onPressed, isNull, reason: 'no name yet');
    await tester.enterText(find.byType(TextField).at(1), 'Leo');
    await tester.pump();
    await tester.tap(find.text('Join sale'));
    await tester.pumpAndSettle();
    expect(find.text('Made so far'), findsOneWidget);
    await leave(tester);
  });

  testWidgets('items: empty sale says "Add your first item"', (tester) async {
    await pumpApp(tester, FakeCloud());
    expect(find.text('Saturday sale'), findsOneWidget);
    expect(find.text(r'$0'), findsOneWidget);
    expect(find.text('Add your first item'), findsOneWidget);
    await leave(tester);
  });

  testWidgets('items: Sold shows the snackbar with Undo; already sold shows the sheet', (tester) async {
    final cloud = FakeCloud()
      ..addItem('Brass table lamp', 1500, 'o-mom')
      ..addItem('Fishing rod', 2000, 'o-dad');
    cloud.soldElsewhere['i-2'] = 'Leo';
    await pumpApp(tester, cloud);
    expect(find.text('Brass table lamp'), findsOneWidget);
    expect(find.text('All · 2'), findsOneWidget);

    await tester.tap(find.text('Sold').first);
    await tester.pumpAndSettle();
    expect(find.text('You · now'), findsOneWidget);
    expect(find.text(r'$15'), findsWidgets);
    expect(find.text('Undo'), findsOneWidget);

    await tester.tap(find.text('Sold').first); // the fishing rod, sold on another phone
    await tester.pumpAndSettle();
    expect(find.text('Already sold by Leo'), findsOneWidget);
    expect(find.text('Counted once in the total'), findsOneWidget);
    await tester.tap(find.text('Got it'));
    await tester.pumpAndSettle();
    await leave(tester);
  });

  testWidgets('no connection: banner with Retry and skeletons', (tester) async {
    final cloud = FakeCloud()..offline = true;
    await pumpApp(tester, cloud);
    expect(find.text('No connection'), findsOneWidget);
    expect(find.text('Sales need internet so nothing is sold twice.'), findsOneWidget);
    cloud.offline = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('No connection'), findsNothing);
    expect(find.text('Made so far'), findsOneWidget);
    await leave(tester);
  });

  testWidgets('new item: next number, owner color, Add item #n', (tester) async {
    final cloud = FakeCloud()..addItem('Lamp', 1500, 'o-mom');
    await pumpApp(tester, cloud);
    await tester.tap(find.byKey(newItemButtonKey));
    await tester.pumpAndSettle();
    expect(find.text('#2'), findsWidgets);
    await tester.enterText(find.byType(TextField).at(0), 'Green armchair');
    await tester.enterText(find.byType(TextField).at(1), '40');
    await tester.tap(find.text('Dad'));
    await tester.pump();
    await tester.tap(find.text('Add item #2'));
    await tester.pumpAndSettle();
    expect(cloud.items.last['title'], 'Green armchair');
    expect(cloud.items.last['price_cents'], 4000);
    expect(find.text('Add item #3'), findsOneWidget);
    await leave(tester);
  });

  testWidgets('summary: one row per owner and the check line', (tester) async {
    final cloud = FakeCloud()
      ..addItem('A', 18500, 'o-mom', soldBy: 'Leo')
      ..addItem('B', 6000, 'o-dad', soldBy: 'Mom')
      ..addItem('C', 3200, 'o-leo', soldBy: 'Leo')
      ..addItem('D', 900, 'o-leo');
    await pumpApp(tester, cloud);
    await tester.tap(find.bySemanticsLabel('Summary'));
    await tester.pumpAndSettle();
    expect(find.text('End of day'), findsOneWidget);
    expect(find.text(r'$185'), findsOneWidget);
    expect(find.text(r'$185 + $60 + $32 = $277'), findsOneWidget);
    expect(find.text('3 sold'), findsOneWidget);
    expect(find.text('1 left'), findsOneWidget);
    await leave(tester);
  });

  testWidgets('long-press the sale name: test crash', (tester) async {
    final cloud = FakeCloud();
    final services = fakeServices(cloud);
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(App(services: services));
    await tester.pumpAndSettle();
    await tester.longPress(find.text('Saturday sale'));
    expect((services.diagnostics as FakeDiagnostics).crashes, 1);
    await leave(tester);
  });
}
