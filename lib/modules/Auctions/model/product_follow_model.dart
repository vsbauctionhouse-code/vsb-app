class FollowProductModel {
  final int code;
  final String message;
  final List<FollowProduct> data;

  FollowProductModel({
    required this.code,
    required this.message,
    required this.data,
  });

  factory FollowProductModel.fromJson(Map<String, dynamic> json) {
    return FollowProductModel(
      code: json['code'] ?? 0,
      message: json['message'] ?? '',
      data: (json['data'] as List? ?? [])
          .map((e) => FollowProduct.fromJson(e))
          .toList(),
    );
  }
}

class FollowProduct {
  final String id;
  final String productName;
  final List<String> productPhotos;
  final int estimatePrice;

  FollowProduct({
    required this.id,
    required this.productName,
    required this.productPhotos,
    required this.estimatePrice,
  });

  factory FollowProduct.fromJson(Map<String, dynamic> json) {
    return FollowProduct(
      id: json['_id'] ?? '',
      productName: json['productName'] ?? '',
      productPhotos:
      (json['productPhotos'] as List? ?? []).map((e) => e.toString()).toList(),
      estimatePrice: json['estimatePrice'] ?? 0,
    );
  }
}