class BuyNowCategoryModel {
  final int code;
  final String message;
  final CategoryDataWrapper? data;

  BuyNowCategoryModel({
    required this.code,
    required this.message,
    this.data,
  });

  factory BuyNowCategoryModel.fromJson(Map<String, dynamic> json) {
    return BuyNowCategoryModel(
      code: json['code'] ?? 0,
      message: json['message'] ?? '',
      data: json['data'] != null
          ? CategoryDataWrapper.fromJson(json['data'])
          : null,
    );
  }
}

class CategoryDataWrapper {
  final List<BuyNowCategory> data;
  final int totalPages;

  CategoryDataWrapper({
    required this.data,
    required this.totalPages,
  });

  factory CategoryDataWrapper.fromJson(Map<String, dynamic> json) {
    return CategoryDataWrapper(
      data: (json['data'] as List? ?? [])
          .map((e) => BuyNowCategory.fromJson(e))
          .toList(),
      totalPages: json['totalPages'] ?? 1,
    );
  }
}

class BuyNowCategory {
  final String categoryId;
  final String categoryName;
  final String categoryLogo;
  final int totalItems;
  final bool isSubCategory;

  BuyNowCategory({
    required this.categoryId,
    required this.categoryName,
    required this.categoryLogo,
    required this.totalItems,
    required this.isSubCategory,
  });

  factory BuyNowCategory.fromJson(Map<String, dynamic> json) {
    return BuyNowCategory(
      categoryId: json['categoryId'] ?? '',
      categoryName: json['categoryName'] ?? '',
      categoryLogo: json['categoryLogo'] ?? '',
      totalItems: json['totalItems'] ?? 0,
      isSubCategory: json['isSubCategory'] ?? false,
    );
  }
}