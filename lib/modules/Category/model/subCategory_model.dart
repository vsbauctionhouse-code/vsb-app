class BuyNowSubCategoryModel {
  final int code;
  final String message;
  final List<BuyNowSubCategory> data;

  BuyNowSubCategoryModel({
    required this.code,
    required this.message,
    required this.data,
  });

  factory BuyNowSubCategoryModel.fromJson(Map<String, dynamic> json) {
    return BuyNowSubCategoryModel(
      code: json['code'] ?? 0,
      message: json['message'] ?? '',
      data: (json['data'] as List? ?? [])
          .map((e) => BuyNowSubCategory.fromJson(e))
          .toList(),
    );
  }
}

class BuyNowSubCategory {
  final String subCategoryId;
  final String subCategoryName;
  final String subCategoryLogo;
  final int totalItems;

  BuyNowSubCategory({
    required this.subCategoryId,
    required this.subCategoryName,
    required this.subCategoryLogo,
    required this.totalItems,
  });

  factory BuyNowSubCategory.fromJson(Map<String, dynamic> json) {
    return BuyNowSubCategory(
      subCategoryId: json['subCategoryId'] ?? '',
      subCategoryName: json['subCategoryName'] ?? '',
      subCategoryLogo: json['subCategoryLogo'] ?? '',
      totalItems: json['totalItems'] ?? 0,
    );
  }
}