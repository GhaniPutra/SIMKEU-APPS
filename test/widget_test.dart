// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:simkeu/core/constants/api_constants.dart';
import 'package:simkeu/models/product_model.dart';
import 'package:simkeu/providers/cart_provider.dart';

void main() {
  test('maps image path from product API to public Laravel URL', () {
    final product = ProductModel.fromJson({
      'id': 1,
      'name': 'Kopi Susu',
      'buy_price': '10000',
      'sell_price': '15000',
      'stock': 5,
      'unit': 'pcs',
      'image': 'products/kopi-susu.jpg',
    });

    expect(product.image, 'products/kopi-susu.jpg');
    expect(
      ApiConstants.productImageUrl(product.image),
      '${ApiConstants.serverUrl}/storage/products/kopi-susu.jpg',
    );
  });

  test('applies event fixed discounts and tax to the cart total', () {
    final product = ProductModel.fromJson({
      'id': 2,
      'name': 'Kopi Susu',
      'buy_price': '50',
      'sell_price': '100',
      'stock': 5,
      'unit': 'gelas',
      'discount_rate': '10',
      'tax_rate': '10',
      'event_promotion': {
        'discount_type': 'fixed',
        'discount_value': '20',
      },
    });
    final cart = CartProvider()..addProduct(product, quantity: 2);

    expect(product.discountedPrice, 70);
    expect(cart.subtotal, 200);
    expect(cart.discount, 60);
    expect(cart.tax, 14);
    expect(cart.total, 154);
  });

  test('applies event percentage after the product discount', () {
    final product = ProductModel.fromJson({
      'id': 3,
      'name': 'Teh',
      'buy_price': '50',
      'sell_price': '100',
      'stock': 5,
      'unit': 'gelas',
      'discount_rate': '10',
      'event_promotion': {
        'discount_type': 'percentage',
        'discount_value': '15',
      },
    });

    expect(product.discountForQuantity(2), 47);
    expect(product.discountedPrice, 76.5);
  });
}
