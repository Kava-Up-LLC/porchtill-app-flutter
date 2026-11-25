import 'package:intl/intl.dart';

import '../../owners/data/owner.dart';

enum ItemFilter { all, available, sold }

/// One thing for sale, with its sticker number.
class Item {
  const Item({
    required this.id,
    required this.number,
    required this.title,
    required this.priceCents,
    required this.owner,
    required this.isSold,
    this.soldByName,
    this.soldAt,
    this.soldByMe = false,
  });

  factory Item.fromJson(Map<String, dynamic> j) => Item(
    id: j['id'] as String,
    number: (j['number'] as num).toInt(),
    title: j['title'] as String,
    priceCents: (j['price_cents'] as num).toInt(),
    owner: Owner.fromJson(Map<String, dynamic>.from(j['owner'] as Map)),
    isSold: j['status'] == 'sold',
    soldByName: j['sold_by_name'] as String?,
    soldAt: j['sold_at'] == null ? null : DateTime.tryParse(j['sold_at'] as String)?.toLocal(),
    soldByMe: j['sold_by_me'] == true,
  );

  final String id;
  final int number;
  final String title;
  final int priceCents;
  final Owner owner;
  final bool isSold;
  final String? soldByName;
  final DateTime? soldAt;
  final bool soldByMe;

  /// The sold chip: "Leo · 10:42", or "You · now" for this phone's sale in the last minute.
  String? soldLabel(DateTime now) {
    if (!isSold) return null;
    final who = soldByMe ? 'You' : (soldByName ?? 'Someone');
    final at = soldAt;
    if (at == null) return who;
    if (soldByMe && now.difference(at).inSeconds < 60) return '$who · now';
    return '$who · ${DateFormat('h:mm').format(at)}';
  }
}

/// "8 seconds ago", "1 minute ago", "3 minutes ago", "2 hours ago".
String agoText(int seconds) {
  String unit(int n, String word) => '$n $word${n == 1 ? '' : 's'} ago';
  if (seconds < 60) return unit(seconds < 1 ? 1 : seconds, 'second');
  if (seconds < 3600) return unit(seconds ~/ 60, 'minute');
  return unit(seconds ~/ 3600, 'hour');
}
