class ProductData {
  final int totalPage;
  final List<ProductItem> auction;
  final List<ProductItem> buyNow;

  ProductData({
    required this.totalPage,
    required this.auction,
    required this.buyNow,
  });

  factory ProductData.fromJson(Map<String, dynamic> json) {
    return ProductData(
      totalPage: json['totalPage'] ?? 1,
      auction: (json['auction'] as List? ?? []).map((e) => ProductItem.fromJson(e)).toList(),
      buyNow: (json['buyNow'] as List? ?? []).map((e) => ProductItem.fromJson(e)).toList(),
    );
  }
}

class ProductListResponse {
  final int code;
  final String message;
  final ProductData data;

  ProductListResponse({
    required this.code,
    required this.message,
    required this.data,
  });

  factory ProductListResponse.fromJson(Map<String, dynamic> json) {
    return ProductListResponse(
      code: json['code'] ?? 0,
      message: json['message'] ?? '',
      data: ProductData.fromJson(json['data'] ?? {}),
    );
  }
}

class ProductItem {
  final String productId;
  final String productName;
  final List<String> productPhoto;
  final bool isActive;
  final int? estimatePrice;
  final int? sellPrice;
  final String source;
  final String? auctionId;
  final DateTime? endDate;

  ProductItem({
    required this.productId,
    required this.productName,
    required this.productPhoto,
    required this.isActive,
    required this.source,
    this.estimatePrice,
    this.sellPrice,
    this.auctionId,
    this.endDate,
  });

  factory ProductItem.fromJson(Map<String, dynamic> json) {
    return ProductItem(
      productId: json['productId'] ?? '',
      productName: json['productName'] ?? '',
      productPhoto:
      (json['productPhoto'] as List? ?? []).map((e) => e.toString()).toList(),
      isActive: json['isActive'] ?? false,
      estimatePrice: json['estimatePrice'],
      sellPrice: json['sellPrice'],
      source: json['source'] ?? '',
      auctionId: json['auctionId'],
      endDate: json['endDate'] != null
          ? DateTime.tryParse(json['endDate'])
          : null,
    );
  }
}