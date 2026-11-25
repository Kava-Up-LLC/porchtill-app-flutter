// The real app, on a real device or simulator, against the real AppAmbit backend — no fakes.
// Two runs, one per phone, so an iPhone and an Android share one sale (spec §9):
//
//   1. flutter test integration_test/real_run_test.dart -d <iphone>
//        Starts a sale as "Mom", adds owners Mom and Leo, two items, sells the lamp.
//        Prints CODE=…, SALE_ID=…, MOM_DEVICE=…, BOARD_ID=…
//   2. flutter test integration_test/real_run_test.dart -d <android> \
//        --dart-define=CODE=… --dart-define=MOM_DEVICE=… --dart-define=BOARD_ID=…
//        Joins with the code as "Leo", sees the same total, and taps Sold on the skateboard that
//        "Mom" sold a moment before from her phone (its list was not refreshed): Already sold by Mom.
//
// It writes real rows for a throwaway sale; delete them afterwards by SALE_ID.
import 'dart:io';

import 'package:appambit_sdk_flutter/appambit_sdk_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:porchtill_app/app.dart';
import 'package:porchtill_app/app_services.dart';
import 'package:porchtill_app/core/appambit/analytics.dart';
import 'package:porchtill_app/core/appambit/cloud_service.dart';
import 'package:porchtill_app/core/appambit/diagnostics.dart';
import 'package:porchtill_app/core/local_store.dart';
import 'package:porchtill_app/core/widgets/floating_tab_bar.dart';

const code = String.fromEnvironment('CODE');
const momDevice = String.fromEnvironment('MOM_DEVICE');
const boardId = String.fromEnvironment('BOARD_ID');

Future<AppServices> realServices() async {
  SharedPreferences.setMockInitialValues({}); // a brand-new phone
  await dotenv.load();
  final appKey = Platform.isIOS ? dotenv.env['APPAMBIT_IOS_APP_KEY'] : dotenv.env['APPAMBIT_ANDROID_APP_KEY'];
  expect(appKey, isNotEmpty, reason: '.env must hold the app keys');
  await AppAmbitSdk.start(appKey: appKey!);
  return AppServices(
    cloud: AppAmbitCloudService(),
    analytics: const AppAmbitAnalytics(),
    diagnostics: const AppAmbitDiagnostics(),
    store: await PrefsStore.open(),
  );
}

/// Pumps until [finder] shows up (the cloud answers in its own time).
Future<void> waitFor(WidgetTester tester, Finder finder, String what, {int seconds = 40}) async {
  final end = DateTime.now().add(Duration(seconds: seconds));
  while (DateTime.now().isBefore(end)) {
    await tester.pump(const Duration(milliseconds: 250));
    if (finder.evaluate().isNotEmpty) return;
  }
  final onScreen = find
      .byType(Text)
      .evaluate()
      .map((e) => (e.widget as Text).data ?? (e.widget as Text).textSpan?.toPlainText())
      .join(' | ');
  fail('Timed out waiting for $what. On screen: $onScreen');
}

/// Pumps until [ready] is true.
Future<void> waitUntil(WidgetTester tester, bool Function() ready, String what, {int seconds = 40}) async {
  final end = DateTime.now().add(Duration(seconds: seconds));
  while (DateTime.now().isBefore(end)) {
    await tester.pump(const Duration(milliseconds: 250));
    if (ready()) return;
  }
  fail('Timed out waiting for $what');
}

Future<void> tapWhenReady(WidgetTester tester, Finder finder, String what) async {
  await waitFor(tester, finder, what);
  await tester.ensureVisible(finder.first);
  await tester.pump(const Duration(milliseconds: 300));
  await tester.tap(finder.first);
  await tester.pump(const Duration(milliseconds: 300));
}

Future<void> type(WidgetTester tester, Finder field, String text) async {
  await tester.enterText(field, text);
  await tester.pump(const Duration(milliseconds: 200));
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Porchtill on the real backend — ${code.isEmpty ? 'phone 1 starts' : 'phone 2 joins'}', (tester) async {
    final s = await realServices();
    await tester.pumpWidget(App(services: s));
    await tester.pump(const Duration(seconds: 1));
    final platform = Platform.isIOS ? 'iOS' : 'Android';

    if (code.isEmpty) {
      // ---------------------------------------------------------------- HU-01: start a sale
      await tapWhenReady(tester, find.text('Start a sale'), 'Start a sale');
      await waitFor(tester, find.text('Get a code'), 'the start sheet');
      await type(tester, find.byType(TextField).at(0), 'Mom');
      await type(tester, find.byType(TextField).at(1), 'E2E sale');
      await tapWhenReady(tester, find.text('Get a code'), 'Get a code');
      await waitFor(tester, find.text('Start adding items'), 'New sale');
      expect(s.session.code, matches(RegExp(r'^[ABCDEFGHJKMNPQRSTUVWXYZ2-9]{6}$')));

      // ---------------------------------------------------------------- HU-03: owners
      for (final (i, name) in ['Mom', 'Leo'].indexed) {
        await tapWhenReady(tester, find.text('+ Add owner'), 'Add owner');
        await waitFor(tester, find.text('Sticker color'), 'the Add owner sheet');
        await type(tester, find.byType(TextField).last, name);
        await tapWhenReady(tester, find.text('Add $name'), 'Add $name');
        await waitUntil(tester, () => s.session.owners.length == i + 1, 'owner $name in the cloud');
        await waitUntil(tester, () => find.text('Sticker color').evaluate().isEmpty, 'the sheet to close');
      }
      expect(s.session.owners.map((o) => o.colorHex), ['#F28AB2', '#6AA5F2']);
      await tapWhenReady(tester, find.text('Start adding items'), 'Start adding items');
      await waitFor(tester, find.text('Add your first item'), 'the empty Items');

      // ---------------------------------------------------------------- HU-04: items with numbers
      await tapWhenReady(tester, find.byKey(newItemButtonKey), 'the +');
      for (final (title, price, owner, n) in [('Brass table lamp', '15', 'Mom', 1), ('Skateboard', '18', 'Leo', 2)]) {
        await waitFor(tester, find.text('Add item #$n'), 'Add item #$n');
        await type(tester, find.byType(TextField).at(0), title);
        await type(tester, find.byType(TextField).at(1), price);
        await tapWhenReady(tester, find.text(owner), 'owner $owner');
        await tapWhenReady(tester, find.text('Add item #$n'), 'Add item #$n');
      }
      await waitFor(tester, find.text('Add item #3'), 'the next number');
      await tester.pageBack();
      await waitFor(tester, find.text('Brass table lamp'), 'the lamp in Items');

      // ---------------------------------------------------------------- HU-06: sell
      await tapWhenReady(tester, find.text('Sold'), 'Sold on the lamp');
      await waitFor(tester, find.text('You · now'), '"You · now"');
      await waitFor(tester, find.text(r'$15'), 'the total');
      await waitFor(tester, find.textContaining('#1 sold'), 'the snackbar');

      // ---------------------------------------------------------------- HU-08: summary
      await tapWhenReady(tester, find.bySemanticsLabel('Summary'), 'the Summary tab');
      await waitFor(tester, find.text(r'$15 + $0 = $15'), 'the check line');

      final board = (await s.items.list(s.session.saleId!)).items.firstWhere((i) => i.number == 2);
      debugPrint(
        '[$platform] CODE=${s.session.code} SALE_ID=${s.session.saleId} '
        'MOM_DEVICE=${s.store.deviceId} BOARD_ID=${board.id}',
      );
    } else {
      // ---------------------------------------------------------------- HU-02: join with the code
      await tapWhenReady(tester, find.text('Join with a code'), 'Join with a code');
      await waitFor(tester, find.text('Join a sale'), 'Join');
      final messy = '${code.substring(0, 3).toLowerCase()} ${code.substring(3).toLowerCase()}';
      await type(tester, find.byType(TextField).at(0), messy);
      // With the keyboard up the card sits below the fold; close it, like a person would.
      FocusManager.instance.primaryFocus?.unfocus();
      await waitFor(tester, find.textContaining('Started by Mom'), 'the sale card');
      await type(tester, find.byType(TextField).at(1), 'Leo');
      FocusManager.instance.primaryFocus?.unfocus();
      await tapWhenReady(tester, find.text('Join sale'), 'Join sale');

      // Same items and total as the iPhone.
      await waitFor(tester, find.text('Made so far'), 'Items');
      await waitFor(tester, find.text(r'$15'), 'the same total as the iPhone');
      expect(find.text('Brass table lamp'), findsOneWidget);
      expect(find.textContaining('Mom ·'), findsOneWidget, reason: 'the lamp shows who sold it');
      await waitFor(tester, find.text('Live on 2 phones'), '"Live on 2 phones"');

      // ---------------------------------------------------------------- HU-06: already sold
      // Mom sells the skateboard from her phone right now; this list still shows it available.
      final mom = await s.cloud.call('sell', {'device_id': momDevice, 'sale_id': s.session.saleId, 'item_id': boardId});
      expect(mom['ok'], isTrue);
      await tapWhenReady(tester, find.text('Sold'), 'Sold on the skateboard');
      await waitFor(tester, find.text('Already sold by Mom'), '"Already sold by Mom"');
      expect(find.text('Counted once in the total'), findsOneWidget);
      await tapWhenReady(tester, find.text('Got it'), 'Got it');

      // ---------------------------------------------------------------- HU-08: summary adds up
      await tapWhenReady(tester, find.bySemanticsLabel('Summary'), 'the Summary tab');
      await waitFor(tester, find.text(r'$18 + $15 = $33'), 'the check line');
      debugPrint('[$platform] JOINED SALE_ID=${s.session.saleId} — already sold and summary OK');
    }
  });
}
