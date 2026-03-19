class UpdateCartModel {
  final int code;
  final String message;
  final CartData data;

  UpdateCartModel({
    required this.code,
    required this.message,
    required this.data,
  });

  factory UpdateCartModel.fromJson(Map<String, dynamic> json) {
    return UpdateCartModel(
      code: json['code'],
      message: json['message'],
      data: CartData.fromJson(json['data']),
    );
  }
}

class CartData {
  final int totalPrice;
  final List<Product> inStock;
  final List<Product> outOfStock;

  CartData({
    required this.totalPrice,
    required this.inStock,
    required this.outOfStock,
  });

  factory CartData.fromJson(Map<String, dynamic> json) {
    return CartData(
      totalPrice: json['totalPrice'],
      inStock: (json['inStock'] as List)
          .map((e) => Product.fromJson(e))
          .toList(),
      outOfStock: (json['outOfStock'] as List)
          .map((e) => Product.fromJson(e))
          .toList(),
    );
  }
}

class Product {
  final String id;
  final String productName;
  final List<String> productPhotos;
  final int sellPrice;
  final bool isActive;

  Product({
    required this.id,
    required this.productName,
    required this.productPhotos,
    required this.sellPrice,
    required this.isActive,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['_id'],
      productName: json['productName'],
      productPhotos: List<String>.from(json['productPhotos']),
      sellPrice: json['sellPrice'],
      isActive: json['isActive'],
    );
  }
}