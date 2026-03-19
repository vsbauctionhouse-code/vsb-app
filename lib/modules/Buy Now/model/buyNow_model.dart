class BuyNowResponse {
  final int code;
  final String message;
  final List<BuyNowItem> data;

  BuyNowResponse({
    required this.code,
    required this.message,
    required this.data,
  });

  factory BuyNowResponse.fromJson(Map<String, dynamic> json) {
    return BuyNowResponse(
      code: json['code'] ?? 0,
      message: json['message'] ?? "",
      data: json['data'] != null
          ? List<BuyNowItem>.from(
        json['data'].map((x) => BuyNowItem.fromJson(x)),
      )
          : [],
    );
  }
}

class BuyNowItem {
  final String id;
  final String productName;
  final List<String> productPhotos;
  final int sellPrice;
  final bool isActive; // ✅ added

  BuyNowItem({
    required this.id,
    required this.productName,
    required this.productPhotos,
    required this.sellPrice,
    required this.isActive, // ✅ added
  });

  factory BuyNowItem.fromJson(Map<String, dynamic> json) {
    return BuyNowItem(
      id: json['_id'] ?? "",
      productName: json['productName'] ?? "",
      productPhotos: json['productPhotos'] != null
          ? List<String>.from(json['productPhotos'])
          : [],
      sellPrice: json['sellPrice'] ?? 0,
      isActive: json['isActive'] ?? false, // ✅ added
    );
  }
}