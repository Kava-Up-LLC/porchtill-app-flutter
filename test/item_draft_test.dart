import 'package:flutter_test/flutter_test.dart';
import 'package:porchtill_app/features/items/data/item.dart';
import 'package:porchtill_app/features/items/item_draft.dart';
import 'package:porchtill_app/features/owners/data/owner.dart';

void main() {
  test('valid only with a title, a price above \$0 and an owner', () {
    const ok = ItemDraft(title: 'Green armchair', price: '40', ownerId: 'dad');
    expect(ok.isValid, isTrue);
    expect(ok.priceCents, 4000);
    expect(ok.copyWith(title: '   ').isValid, isFalse);
    expect(const ItemDraft(title: 'Lamp', price: '40').isValid, isFalse);
    expect(ok.copyWith(price: '0').isValid, isFalse);
    expect(ok.copyWith(title: 'x' * 41).isValid, isFalse);
  });

  test('cleared keeps the owner and empties the rest', () {
    final c = const ItemDraft(title: 'Lamp', price: '15', ownerId: 'mom').cleared();
    expect(c.title, '');
    expect(c.price, '');
    expect(c.ownerId, 'mom');
  });

  test('sold label: "You · now" for this phone in the last minute, else who and when', () {
    const owner = Owner(id: 'o', name: 'Mom', colorHex: '#F28AB2');
    final at = DateTime(2026, 11, 28, 10, 42);
    Item item({bool me = false}) => Item(
      id: 'i',
      number: 12,
      title: 'Lamp',
      priceCents: 1500,
      owner: owner,
      isSold: true,
      soldByName: 'Leo',
      soldAt: at,
      soldByMe: me,
    );
    expect(item(me: true).soldLabel(at.add(const Duration(seconds: 5))), 'You · now');
    expect(item(me: true).soldLabel(at.add(const Duration(minutes: 5))), 'You · 10:42');
    expect(item().soldLabel(at), 'Leo · 10:42');
    expect(agoText(8), '8 seconds ago');
    expect(agoText(61), '1 minute ago');
  });

  test('free colors follow DESIGN.md order', () {
    const owners = [
      Owner(id: 'a', name: 'Mom', colorHex: '#F28AB2'),
      Owner(id: 'b', name: 'Dad', colorHex: '#6AA5F2'),
      Owner(id: 'c', name: 'Leo', colorHex: '#F6C445'),
    ];
    expect(freeColors(owners).first, '#6ECF97');
    expect(freeColors(owners), hasLength(4));
  });
}
