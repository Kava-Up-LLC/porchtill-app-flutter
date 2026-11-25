import 'dart:io';

import 'package:appambit_sdk_flutter/appambit_sdk_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'app.dart';
import 'app_services.dart';
import 'core/appambit/analytics.dart';
import 'core/appambit/cloud_service.dart';
import 'core/appambit/diagnostics.dart';
import 'core/local_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.dark);
  await dotenv.load();

  // One AppAmbit app per platform (Porchtill - App - iOS / - Android); both share PorchtillDb.
  final appKey = Platform.isIOS ? dotenv.env['APPAMBIT_IOS_APP_KEY'] : dotenv.env['APPAMBIT_ANDROID_APP_KEY'];
  if (appKey != null && appKey.isNotEmpty) await AppAmbitSdk.start(appKey: appKey);

  final services = AppServices(
    cloud: AppAmbitCloudService(),
    analytics: const AppAmbitAnalytics(),
    diagnostics: const AppAmbitDiagnostics(),
    store: await PrefsStore.open(),
  );
  runApp(App(services: services));
}
