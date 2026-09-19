class FilterProductResponse {
  final int code;
  final String message;
  final FilterProductData data;

  FilterProductResponse({
    required this.code,
    required this.message,
    required this.data,
  });

  factory FilterProductResponse.fromJson(Map<String, dynamic> json) {
    return FilterProductResponse(
      code: json['code'] ?? 0,
      message: json['message'] ?? '',
      data: FilterProductData.fromJson(
        json['data'] ?? {},
      ),
    );
  }
}

class FilterProductData {
  final List<FilterProduct> data;
  final int totalPages;

  FilterProductData({
    required this.data,
    required this.totalPages,
  });

  factory FilterProductData.fromJson(Map<String, dynamic> json) {
    return FilterProductData(
      data: (json['data'] as List? ?? [])
          .map((e) => FilterProduct.fromJson(e))
          .toList(),
      totalPages: json['totalPages'] ?? 0,
    );
  }
}

class FilterProduct {
  final String id;
  final String productName;
  final List<String> productPhotos;
  final int estimatePrice;
  final int reservePrice;
  final int currentBid;
  final int sellPrice;
  final bool isActive;
  final String auctionId;
  final DateTime? endDate;
  final String source;

  FilterProduct({
    required this.id,
    required this.productName,
    required this.productPhotos,
    required this.estimatePrice,
    required this.reservePrice,
    required this.currentBid,
    required this.sellPrice,
    required this.isActive,
    required this.auctionId,
    required this.source,
    this.endDate,
  });

  factory FilterProduct.fromJson(Map<String, dynamic> json) {
    return FilterProduct(
      id: json['_id'] ?? '',
      productName: json['productName'] ?? '',
      productPhotos: (json['productPhotos'] as List? ?? [])
          .map((e) => e.toString())
          .toList(),
      estimatePrice: json['estimatePrice'] ?? 0,
      reservePrice: json['reservePrice'] ?? 0,
      currentBid: json['currentBid'] ?? 0,
      sellPrice: json['sellPrice'] ?? 0,
      source: json['source'] ?? '',
      isActive: json['isActive'] ?? false,
      auctionId: json['auctionId'] ?? '',
      endDate: json['endDate'] != null
          ? DateTime.tryParse(json['endDate'].toString())
          : null,
    );
  }
}