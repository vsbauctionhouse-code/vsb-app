class AuctionProductsResponse {
  final int? code;
  final String? message;
  final AuctionProductsData? data;

  AuctionProductsResponse({
    this.code,
    this.message,
    this.data,
  });

  factory AuctionProductsResponse.fromJson(Map<String, dynamic> json) {
    return AuctionProductsResponse(
      code: json['code'],
      message: json['message'],
      data: json['data'] != null
          ? AuctionProductsData.fromJson(json['data'])
          : null,
    );
  }
}

class AuctionProduct {
  final String id;
  final String productName;
  final List<String> productPhotos;
  final int estimatePrice;
  final int currentBid;
  final bool isActive;
  final bool isFavourite;
  final bool isFollow;
  final String reservePrice;


  AuctionProduct({
    required this.id,
    required this.productName,
    required this.productPhotos,
    required this.estimatePrice,
    required this.currentBid,
    required this.isActive,
    required this.isFavourite,
    required this.isFollow,
    required this.reservePrice,
  });

  factory AuctionProduct.fromJson(Map<String, dynamic> json) {
    return AuctionProduct(
      id: json['_id'] ?? '',
      productName: json['productName'] ?? '',
      productPhotos: json['productPhotos'] != null
          ? List<String>.from(json['productPhotos'])
          : [],
      estimatePrice: json['estimatePrice'] ?? 0,
      currentBid: json['currentBid'] ?? 0,
      isActive: json['isActive'] ?? false,
      reservePrice: json['reservePrice']?.toString() ?? '',
      isFavourite: json['isFavourite'] ?? false,
      isFollow: json['isFollow'] ?? false,
    );
  }
}

class AuctionProductsData {
  final List<AuctionProduct> products;

  AuctionProductsData({required this.products});

  factory AuctionProductsData.fromJson(Map<String, dynamic> json) {
    return AuctionProductsData(
      products: json['Products'] != null
          ? List<AuctionProduct>.from(
        json['Products'].map((x) => AuctionProduct.fromJson(x)),
      )
          : [],
    );
  }
}