// Fires the test crash of spec §10 the way the video does it: a long press on the sale name on
// Items. The crash then shows up in that app's Diagnostics in AppAmbit (it is sent the next time
// the app opens).
//
//   flutter test integration_test/test_crash_test.dart -d <device> \
//     --dart-define=SALE_ID=… --dart-define=DEVICE_ID=…
//
// The app is meant to go down, so this file is on its own and is not part of `flutter test`.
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

const saleId = String.fromEnvironment('SALE_ID');
const deviceId = String.fromEnvironment('DEVICE_ID');

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('long-pressing the sale name raises the test crash', (tester) async {
    await dotenv.load();
    final appKey = Platform.isIOS ? dotenv.env['APPAMBIT_IOS_APP_KEY'] : dotenv.env['APPAMBIT_ANDROID_APP_KEY'];
    await AppAmbitSdk.start(appKey: appKey!);

    // A phone that is already in a sale, so Items is the first screen.
    SharedPreferences.setMockInitialValues({
      'device_id': deviceId,
      'sale_id': saleId,
      'my_name': 'Mom',
      'sale_name': 'E2E sale',
      'sale_code': 'ABCDEF',
    });
    final services = AppServices(
      cloud: AppAmbitCloudService(),
      analytics: const AppAmbitAnalytics(),
      diagnostics: const AppAmbitDiagnostics(),
      store: await PrefsStore.open(),
    );
    await tester.pumpWidget(App(services: services));
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 150));
    }

    debugPrint('LONG PRESS on the sale name');
    await tester.longPress(find.text('E2E sale').first);
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 150));
    }
    debugPrint('TEST CRASH RAISED');
  });
}
