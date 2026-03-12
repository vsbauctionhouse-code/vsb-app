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

  bool isLoading = false;
  String? errorMessage;

  void _setLoading(bool value) {
    isLoading = value;
    notifyListeners();
  }

  /// CATEGORY
  Future<void> fetchCategories() async {

    _setLoading(true);

    final json = await callGetApi(ApiConstants.buyNowCategory);

    if (json != null && json["code"] == 200) {
      categories = BuyNowCategoryModel.fromJson(json).data;
    }

    _setLoading(false);
  }


  /// SUBCATEGORY
  Future<void> fetchSubCategories(String categoryId) async {

    _setLoading(true);

    final json = await callGetApi(
        "${ApiConstants.buyNowSubCategory}?categoryId=$categoryId");

    if (json != null && json["code"] == 200) {
      subCategories = BuyNowSubCategoryModel.fromJson(json).data;
    }

    _setLoading(false);
  }


  /// PRODUCTS
  Future<void> fetchProducts(String subCategoryId) async {

    _setLoading(true);

    final json = await callGetApi(
        "${ApiConstants.buyNowProducts}?subCategoryId=$subCategoryId");

    if (json != null && json["code"] == 200) {
      products = BuyNowProductsModel.fromJson(json).data;
    }

    _setLoading(false);
  }
}