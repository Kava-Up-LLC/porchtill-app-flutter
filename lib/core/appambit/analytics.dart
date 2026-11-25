import 'package:appambit_sdk_flutter/appambit_sdk_flutter.dart';

/// The usage events of spec §8, in AppAmbit Analytics. No personal data: never a name.
abstract interface class Analytics {
  void track(String event, [Map<String, String> properties]);
}

class AppAmbitAnalytics implements Analytics {
  const AppAmbitAnalytics();

  @override
  void track(String event, [Map<String, String> properties = const {}]) {
    AppAmbitSdk.trackEvent(event, properties).catchError((_) {});
  }
}

/// For tests and for a build without App Keys.
class NoAnalytics implements Analytics {
  NoAnalytics();

  final events = <String>[];

  @override
  void track(String event, [Map<String, String> properties = const {}]) => events.add(event);
}

/// The event names, so a typo can't quietly lose one.
abstract final class Events {
  static const saleCreated = 'sale_created';
  static const saleJoined = 'sale_joined';
  static const ownerAdded = 'owner_added';
  static const itemAdded = 'item_added';
  static const itemSold = 'item_sold';
  static const itemAlreadySold = 'item_already_sold';
  static const saleUndone = 'sale_undone';
  static const summaryViewed = 'summary_viewed';
}
