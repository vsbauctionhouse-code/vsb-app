class BuyNowProductsModel {
  final int code;
  final String message;
  final List<BuyNowProduct> data;

  BuyNowProductsModel({
    required this.code,
    required this.message,
    required this.data,
  });

  factory BuyNowProductsModel.fromJson(Map<String, dynamic> json) {
    return BuyNowProductsModel(
      code: json['code'] ?? 0,
      message: json['message'] ?? '',
      data: (json['data'] as List? ?? [])
          .map((e) => BuyNowProduct.fromJson(e))
          .toList(),
    );
  }
}

class BuyNowProduct {
  final String productId;
  final String productName;
  final List<String> photos;
  final int sellPrice;
  final bool isActive;

  BuyNowProduct({
    required this.productId,
    required this.productName,
    required this.photos,
    required this.sellPrice,
    required this.isActive,
  });

  factory BuyNowProduct.fromJson(Map<String, dynamic> json) {
    return BuyNowProduct(
      productId: json['productId'] ?? '',
      productName: json['productName'] ?? '',
      photos:
      (json['photos'] as List? ?? []).map((e) => e.toString()).toList(),
      sellPrice: json['sellPrice'] ?? 0,
      isActive: json['isActive'] ?? false, // ✅ added
    );
  }
}