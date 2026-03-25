import 'package:flutter/material.dart';

import '../../../core/api/api_service.dart';
import '../../../core/constant/api_url.dart';
import '../model/category_model.dart';
import '../model/product_model.dart';
import '../model/subCategory_model.dart';

class BuyNowCategoryProvider extends ChangeNotifier {

  List<BuyNowCategory> categories = [];
  List<BuyNowSubCategory> subCategories = [];
  List<BuyNowProduct> products = [];

  bool categoryLoading = false;
  bool subCategoryLoading = false;
  bool productLoading = false;

  /// CATEGORY
  Future<void> fetchCategories() async {

    categoryLoading = true;
    notifyListeners();

    final json = await ApiClient().get(ApiConstants.buyNowCategory);
    // final json = await callGetApi(ApiConstants.buyNowCategory);

    if (json != null && json["code"] == 200) {
      categories = BuyNowCategoryModel.fromJson(json).data;
    }

    categoryLoading = false;
    notifyListeners();
  }

  /// SUBCATEGORY
  Future<void> fetchSubCategories(String categoryId) async {

    subCategoryLoading = true;
    notifyListeners();

    final json = await ApiClient().get(
    // final json = await callGetApi(
        "${ApiConstants.buyNowSubCategory}?categoryId=$categoryId");

    if (json != null && json["code"] == 200) {
      subCategories = BuyNowSubCategoryModel.fromJson(json).data;
    }

    subCategoryLoading = false;
    notifyListeners();
  }

  /// PRODUCTS
  Future<void> fetchProducts({
    String? subCategoryId,
    String? categoryId,
  }) async {

    productLoading = true;
    notifyListeners();

    String url = ApiConstants.buyNowProducts;

    if (subCategoryId != null) {
      url = "$url?subCategoryId=$subCategoryId";
    }
    else if (categoryId != null) {
      url = "$url?categoryId=$categoryId";
    }
    final json = await ApiClient().get(url);
    // final json = await callGetApi(url);

    if (json != null && json["code"] == 200) {
      products = BuyNowProductsModel.fromJson(json).data;
    }

    productLoading = false;
    notifyListeners();
  }
}