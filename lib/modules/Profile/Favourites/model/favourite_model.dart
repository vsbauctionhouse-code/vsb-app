class FavouriteModel {
  final int code;
  final String message;
  final List<FavouriteData> data;

  FavouriteModel({
    required this.code,
    required this.message,
    required this.data,
  });

  factory FavouriteModel.fromJson(Map<String, dynamic> json) {
    return FavouriteModel(
      code: json['code'] ?? 0,
      message: json['message'] ?? '',
      data: (json['data'] as List? ?? [])
          .map((e) => FavouriteData.fromJson(e))
          .toList(),
    );
  }
}

class FavouriteData {
  final String id;
  final Product product;

  FavouriteData({
    required this.id,
    required this.product,
  });

  factory FavouriteData.fromJson(Map<String, dynamic> json) {
    return FavouriteData(
      id: json['_id'] ?? '',
      product: Product.fromJson(json['productId'] ?? {}),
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
      id: json['_id'] ?? '',
      productName: json['productName'] ?? '',
      productPhotos:
      (json['productPhotos'] as List? ?? []).map((e) => e.toString()).toList(),
      sellPrice: json['sellPrice'] ?? 0,
      isActive: json['isActive'] ?? false, // ✅ added
    );
  }
}