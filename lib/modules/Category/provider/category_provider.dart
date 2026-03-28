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

  int _categoryRequestId = 0;

  Future<void> fetchCategories({String? search}) async {
    final currentRequestId = ++_categoryRequestId;

    categoryLoading = true;
    notifyListeners();

    try {
      final encodedSearch =
      search != null ? Uri.encodeQueryComponent(search) : "";

      final url =
          "${ApiConstants.buyNowCategory}"
          "${encodedSearch.isNotEmpty ? "?searchData=$encodedSearch" : ""}";

      final json = await ApiClient().get(url);

      /// 🔥 ignore outdated response
      if (currentRequestId != _categoryRequestId) return;

      if (json != null && json["code"] == 200) {
        categories = BuyNowCategoryModel
            .fromJson(json)
            .data;
      } else {
        categories = [];
      }
    } catch (e) {
      if (currentRequestId != _categoryRequestId) return;
      categories = [];
    }

    if (currentRequestId == _categoryRequestId) {
      categoryLoading = false;
      notifyListeners();
    }
  }

  /// SUBCATEGORY
  Future<void> fetchSubCategories(String categoryId) async {
    subCategoryLoading = true;
    notifyListeners();

    final json = await ApiClient().get(
      // final json = await callGetApi(
        "${ApiConstants.buyNowSubCategory}?categoryId=$categoryId");

    if (json != null && json["code"] == 200) {
      subCategories = BuyNowSubCategoryModel
          .fromJson(json)
          .data;
    }

    subCategoryLoading = false;
    notifyListeners();
  }

  int _productRequestId = 0;

  Future<void> fetchProducts({
    String? subCategoryId,
    String? categoryId,
    String? search,
  }) async {
    final currentRequestId = ++_productRequestId;

    productLoading = true;
    notifyListeners();

    try {
      final queryParams = <String, String>{};

      if (subCategoryId != null && subCategoryId.isNotEmpty) {
        queryParams["subCategoryId"] = subCategoryId;
      }

      if (categoryId != null && categoryId.isNotEmpty) {
        queryParams["categoryId"] = categoryId;
      }

      if (search != null && search.isNotEmpty) {
        queryParams["searchData"] =
            Uri.encodeQueryComponent(search);
      }

      final uri = Uri.parse(ApiConstants.buyNowProducts)
          .replace(queryParameters: queryParams);

      final json = await ApiClient().get(uri.toString());

      /// 🔥 Ignore outdated response
      if (currentRequestId != _productRequestId) return;

      if (json != null && json["code"] == 200) {
        products = BuyNowProductsModel
            .fromJson(json)
            .data;
      } else {
        products = [];
      }
    } catch (e) {
      if (currentRequestId != _productRequestId) return;
      products = [];
    }

    if (currentRequestId == _productRequestId) {
      productLoading = false;
      notifyListeners();
    }
  }
}