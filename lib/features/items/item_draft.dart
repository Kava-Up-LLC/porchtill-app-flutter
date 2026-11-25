import '../../core/money.dart';

/// The New item form as plain Dart: title, price and owner, and whether it can be saved.
class ItemDraft {
  const ItemDraft({this.title = '', this.price = '', this.ownerId});

  static const maxTitle = 40;

  final String title;
  final String price;
  final String? ownerId;

  String get cleanTitle => title.trim().replaceAll(RegExp(r'\s+'), ' ');
  int? get priceCents => Money.parse(price);

  bool get titleOk => cleanTitle.isNotEmpty && cleanTitle.length <= maxTitle;
  bool get priceOk => priceCents != null;
  bool get ownerOk => ownerId != null;
  bool get isValid => titleOk && priceOk && ownerOk;

  ItemDraft copyWith({String? title, String? price, String? ownerId}) =>
      ItemDraft(title: title ?? this.title, price: price ?? this.price, ownerId: ownerId ?? this.ownerId);

  /// After saving: a clean form for the next item, same owner (most items in a row are one person's).
  ItemDraft cleared() => ItemDraft(ownerId: ownerId);
}
