// lib/models/product_model.dart
// Model produk untuk POS dan manajemen stok

class ProductModel {
  final int id;
  final String name;
  final int? categoryId;
  final String? categoryName;
  final double buyPrice;
  final double sellPrice;
  final double taxRate;
  final double discountRate;
  final String? eventDiscountType;
  final double eventDiscountValue;
  final int stock;
  final String unit;
  final String? description;
  final String? image;

  const ProductModel({
    required this.id,
    required this.name,
    this.categoryId,
    this.categoryName,
    required this.buyPrice,
    required this.sellPrice,
    this.taxRate = 0,
    this.discountRate = 0,
    this.eventDiscountType,
    this.eventDiscountValue = 0,
    required this.stock,
    required this.unit,
    this.description,
    this.image,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    // Harga bisa berupa String atau num dari API
    double toDouble(dynamic v) =>
        v == null ? 0.0 : double.tryParse(v.toString()) ?? 0.0;
    String? toNullableString(dynamic value) {
      final text = value?.toString().trim();
      return text == null || text.isEmpty ? null : text;
    }

    final eventPromotion = json['event_promotion'] as Map<String, dynamic>?;

    return ProductModel(
      id: json['id'] as int,
      name: json['name'] as String,
      categoryId: json['category_id'] as int?,
      categoryName:
          (json['category'] as Map<String, dynamic>?)?['name'] as String?,
      buyPrice: toDouble(json['buy_price']),
      sellPrice: toDouble(json['sell_price']),
      taxRate: toDouble(json['tax_rate']),
      discountRate: toDouble(json['discount_rate']),
      eventDiscountType: eventPromotion?['discount_type'] as String?,
      eventDiscountValue: toDouble(eventPromotion?['discount_value']),
      stock: (json['stock'] as num?)?.toInt() ?? 0,
      unit: json['unit'] as String? ?? 'pcs',
      description: json['description'] as String?,
      image: toNullableString(
        json['image'] ?? json['image_url'] ?? json['imageUrl'],
      ),
    );
  }

  bool get isEventPromoted =>
      eventDiscountType == 'percentage' || eventDiscountType == 'fixed';

  bool get hasDiscount => discountRate > 0 || isEventPromoted;

  double get discountedPrice => _roundMoney(sellPrice - discountForQuantity(1));

  double discountForQuantity(int quantity) {
    final subtotal = _roundMoney(sellPrice * quantity);
    final productDiscount =
        _roundMoney(subtotal * discountRate.clamp(0, 100) / 100);
    final remaining = (subtotal - productDiscount).clamp(0.0, subtotal);
    final eventDiscount = switch (eventDiscountType) {
      'percentage' =>
        _roundMoney(remaining * eventDiscountValue.clamp(0, 100) / 100),
      'fixed' =>
        (eventDiscountValue * quantity).clamp(0.0, remaining).toDouble(),
      _ => 0.0,
    };
    return _roundMoney(productDiscount + eventDiscount);
  }

  double _roundMoney(double value) => (value * 100).roundToDouble() / 100;

  Map<String, dynamic> toJson() => {
        'name': name,
        'category_id': categoryId,
        'buy_price': buyPrice,
        'sell_price': sellPrice,
        'stock': stock,
        'unit': unit,
        'description': description,
        'image': image,
      };
}
