class BuyNowCategoryModel {
  final int code;
  final String message;
  final List<BuyNowCategory> data;

  BuyNowCategoryModel({
    required this.code,
    required this.message,
    required this.data,
  });

  factory BuyNowCategoryModel.fromJson(Map<String, dynamic> json) {
    return BuyNowCategoryModel(
      code: json['code'] ?? 0,
      message: json['message'] ?? '',
      data: (json['data'] as List? ?? [])
          .map((e) => BuyNowCategory.fromJson(e))
          .toList(),
    );
  }
}

class BuyNowCategory {
  final String categoryId;
  final String categoryName;
  final String categoryLogo;
  final int totalItems;

  BuyNowCategory({
    required this.categoryId,
    required this.categoryName,
    required this.categoryLogo,
    required this.totalItems,
  });

  factory BuyNowCategory.fromJson(Map<String, dynamic> json) {
    return BuyNowCategory(
      categoryId: json['categoryId'] ?? '',
      categoryName: json['categoryName'] ?? '',
      categoryLogo: json['categoryLogo'] ?? '',
      totalItems: json['totalItems'] ?? 0,
    );
  }
}