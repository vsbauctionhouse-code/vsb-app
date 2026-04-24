class PurchaseHistoryResponse {
  final int code;
  final String message;
  final List<PurchaseHistoryItem> data;

  PurchaseHistoryResponse({
    required this.code,
    required this.message,
    required this.data,
  });

  factory PurchaseHistoryResponse.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return PurchaseHistoryResponse(
        code: 0,
        message: "Invalid response",
        data: [],
      );
    }

    return PurchaseHistoryResponse(
      code: json['code'] ?? 0,
      message: json['message'] ?? '',
      data: json['data'] != null
          ? List<PurchaseHistoryItem>.from(
        json['data'].map((x) => PurchaseHistoryItem.fromJson(x)),
      )
          : [],
    );
  }
}

class PurchaseHistoryItem {
  final Product product;
  final double price;

  PurchaseHistoryItem({
    required this.product,
    required this.price,
  });

  factory PurchaseHistoryItem.fromJson(Map<String, dynamic> json) {
    final productList = json['productId'];

    return PurchaseHistoryItem(
      product: (productList is List && productList.isNotEmpty)
          ? Product.fromJson(productList.first)
          : Product.empty(),
      price: (json['price'] ?? 0).toDouble(),
    );
  }
}

class Product {
  final String productName;
  final List<String> productPhotos;

  Product({
    required this.productName,
    required this.productPhotos,
  });

  /// 🔥 Empty fallback constructor (cleaner)
  factory Product.empty() {
    return Product(
      productName: '',
      productPhotos: [],
    );
  }

  factory Product.fromJson(Map<String, dynamic>? json) {
    if (json == null) return Product.empty();

    return Product(
      productName: json['productName'] ?? '',
      productPhotos: json['productPhotos'] != null
          ? List<String>.from(json['productPhotos'])
          : [],
    );
  }
}