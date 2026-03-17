class FilterProductResponse {
  final int code;
  final String message;
  final List<FilterProduct> data;

  FilterProductResponse({
    required this.code,
    required this.message,
    required this.data,
  });

  factory FilterProductResponse.fromJson(Map<String, dynamic> json) {
    return FilterProductResponse(
      code: json['code'] ?? 0,
      message: json['message'] ?? '',
      data: (json['data'] as List? ?? [])
          .map((e) => FilterProduct.fromJson(e))
          .toList(),
    );
  }
}

class FilterProduct {
  final String id;
  final String productName;
  final List<String> productPhotos;
  final int estimatePrice;
  final int sellPrice;
  final String source;

  FilterProduct({
    required this.id,
    required this.productName,
    required this.productPhotos,
    required this.estimatePrice,
    required this.sellPrice,
    required this.source,
  });

  factory FilterProduct.fromJson(Map<String, dynamic> json) {
    return FilterProduct(
      id: json['_id'] ?? '',
      productName: json['productName'] ?? '',
      productPhotos:
      (json['productPhotos'] as List? ?? []).map((e) => e.toString()).toList(),
      estimatePrice: json['estimatePrice'] ?? 0,
      sellPrice: json['sellPrice'] ?? 0,
      source: json['source'] ?? '',
    );
  }
}