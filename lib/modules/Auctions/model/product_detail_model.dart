class ProductDetailsResponse {
  final int code;
  final String message;
  final ProductDetails data;

  ProductDetailsResponse({
    required this.code,
    required this.message,
    required this.data,
  });

  factory ProductDetailsResponse.fromJson(Map<String, dynamic> json) {
    return ProductDetailsResponse(
      code: json['code'],
      message: json['message'],
      data: ProductDetails.fromJson(json['data']),
    );
  }
}

class ProductDetails {
  final String id;
  final String productName;
  final String? subCategoryId;
  final List<String> productPhotos;
  final String productDescription;
  final int reservePrice;
  final int estimatePrice;
  final int stepBid;
  final String status;
  final bool isActive;
  final bool isFollow;
  final SellerInfo? sellerInfo;

  ProductDetails({
    required this.id,
    required this.productName,
    required this.subCategoryId,
    required this.productPhotos,
    required this.productDescription,
    required this.reservePrice,
    required this.estimatePrice,
    required this.status,
    required this.stepBid,
    required this.isActive,
    required this.isFollow,
    this.sellerInfo,
  });

  factory ProductDetails.fromJson(Map<String, dynamic> json) {
    return ProductDetails(
      id: json['_id'],
      productName: json['productName'],
      subCategoryId: json['subCategoryId'] as String?,
      productPhotos: List<String>.from(json['productPhotos']),
      productDescription: json['productDescription'],
      reservePrice: json['reservePrice'],
      estimatePrice: json['estimatePrice'],
      status: json['status'],
      stepBid: json['stepBid'],
      isActive: json['isActive'],
      isFollow: json['isFollow'] ?? false,
      sellerInfo: json['sellerInfo'] != null
          ? SellerInfo.fromJson(json['sellerInfo'])
          : null,
    );
  }
}

class SellerInfo {
  final String id;
  final String sellerName;
  final String sellerMobile;
  final String sellerEmail;
  final String sellerPhoto;

  SellerInfo({
    required this.id,
    required this.sellerName,
    required this.sellerMobile,
    required this.sellerEmail,
    required this.sellerPhoto,
  });

  factory SellerInfo.fromJson(Map<String, dynamic> json) {
    return SellerInfo(
      id: json['_id'],
      sellerName: json['sellerName'],
      sellerMobile: json['sellerMobile'],
      sellerEmail: json['sellerEmail'],
      sellerPhoto: json['sellerPhoto'],
    );
  }
}