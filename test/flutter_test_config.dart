import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';

/// Widget tests lay out with the real Rubik (not the square test font), so an overflow in a test
/// is an overflow on a phone.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  final loader = FontLoader('Rubik');
  for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    final bytes = File('assets/fonts/Rubik-$w.ttf').readAsBytesSync();
    loader.addFont(Future.value(ByteData.view(Uint8List.fromList(bytes).buffer)));
  }
  await loader.load();
  await testMain();
}
