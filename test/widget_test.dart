import 'package:flutter_test/flutter_test.dart';

import 'package:fashion_shop/models/cart_item.dart';
import 'package:fashion_shop/models/clothing.dart';
import 'package:fashion_shop/screens/profile_screen.dart';
import 'package:fashion_shop/services/cart_service.dart';

void main() {
  test('Clothing.fromMap maps clothing document data', () {
    final clothing = Clothing.fromMap('shirt-1', {
      'title': 'Maillot Raja',
      'category': 'Haut',
      'size': 'M',
      'brand': 'Raja Verde',
      'price': 250,
      'imageUrl': 'https://example.com/shirt.jpg',
    });

    expect(clothing.id, 'shirt-1');
    expect(clothing.title, 'Maillot Raja');
    expect(clothing.price, 250);
  });

  test('cart total adds the price of every item', () {
    Clothing createClothing(double price) => Clothing(
      id: 'item-$price',
      title: 'Article',
      category: 'Haut',
      size: 'M',
      brand: 'Raja Verde',
      price: price,
      imageUrl: '',
    );

    final items = [
      CartItem(id: 'cart-1', clothing: createClothing(120)),
      CartItem(id: 'cart-2', clothing: createClothing(250)),
    ];

    expect(CartService.calculateTotal(items), 370);
  });

  test('postal code validation accepts only non-empty numeric values', () {
    expect(validatePostalCode('20000'), isNull);
    expect(validatePostalCode('20A00'), 'Code postal invalide');
    expect(validatePostalCode('  '), 'Champ obligatoire');
  });
}
