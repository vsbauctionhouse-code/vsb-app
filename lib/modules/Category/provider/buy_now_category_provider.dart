import 'package:flutter/material.dart';
import '../../../core/api/api_service.dart';
import '../../../core/constant/api_url.dart';
import '../model/category_model.dart';
import '../model/product_model.dart';
import '../model/subCategory_model.dart';

class BuyNowCategoryProvider extends ChangeNotifier {
  final TextEditingController searchController = TextEditingController();

  List<BuyNowCategory> categories = [];
  List<BuyNowSubCategory> subCategories = [];
  ProductData _productData = ProductData();
  ProductData get productData => _productData;

  bool categoryLoading = false;

  bool _isCategoryListLoading = false;
  bool get isCategoryListLoading => _isCategoryListLoading;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  bool subCategoryLoading = false;
  bool productLoading = false;

  int currentPage = 1;
  int totalPage = 1;

  bool get canLoadMore {
    return currentPage < totalPage;
  }

  int _categoryRequestId = 0;

  Future<void> fetchCategories({
    bool isPagination = false,
    bool fromInit = false,
    int itemsPerPage = 10,
  }) async {
    final currentRequestId = ++_categoryRequestId;

    if (isPagination) {
      if (_isCategoryListLoading || !canLoadMore) return;
    }

    final previousPage = currentPage;

    if (!isPagination) {
      currentPage = 1;
      totalPage = 1;
      categories.clear();
    } else {
      currentPage++;
    }

    if (isPagination) {
      _isCategoryListLoading = true;
      notifyListeners();
    } else if (!fromInit) {
      categoryLoading = true;
      notifyListeners();
    }

    if (fromInit) {
      _isLoading = true;
      notifyListeners();
    }

    _errorMessage = null;

    try {
      final search = searchController.text.trim();

      final queryParams = <String, String>{
        'page': currentPage.toString(),
        'limit': itemsPerPage.toString(),
        'pageSize': itemsPerPage.toString(),
      };

      if (search.isNotEmpty) {
        queryParams['searchData'] = search;
      }

      final url = Uri.parse(ApiConstants.buyNowCategory)
          .replace(queryParameters: queryParams)
          .toString();

      final json = await ApiClient().get(url);

      if (currentRequestId != _categoryRequestId) return;

      if (json == null) {
        currentPage = previousPage;
        _errorMessage = 'No categories available.';
        return;
      }

      final parsedResponse = BuyNowCategoryModel.fromJson(json);

      if (parsedResponse.code != 200) {
        currentPage = previousPage;
        _errorMessage = parsedResponse.message.isNotEmpty
            ? parsedResponse.message
            : 'Failed to fetch categories.';
        return;
      }

      final categoryDataWrapper = parsedResponse.data;

      if (categoryDataWrapper == null || categoryDataWrapper.data.isEmpty) {
        currentPage = previousPage;
        if (!isPagination) {
          categories.clear();
        }
        if (categories.isEmpty) {
          _errorMessage = 'No categories available.';
        }
        return;
      }

      totalPage = categoryDataWrapper.totalPages;

      if (isPagination) {
        categories.addAll(categoryDataWrapper.data);
      } else {
        categories = List<BuyNowCategory>.from(categoryDataWrapper.data);
      }

      _errorMessage = null;
    } catch (e) {
      if (currentRequestId != _categoryRequestId) return;
      currentPage = previousPage;
      _errorMessage = 'Something went wrong. Please try again.';
    } finally {
      if (currentRequestId == _categoryRequestId) {
        categoryLoading = false;
        _isCategoryListLoading = false;
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<void> refreshCategories() async {
    currentPage = 1;
    totalPage = 1;
    categories.clear();

    await fetchCategories(
      isPagination: false,
      fromInit: true,
      itemsPerPage: 10,
    );
  }

  Future<void> loadMoreCategories() async {
    await fetchCategories(
      isPagination: true,
      fromInit: false,
      itemsPerPage: 10,
    );
  }

  Future<void> searchCategories() async {
    await refreshCategories();
  }

  void clearSearch() {
    searchController.clear();
    notifyListeners();
  }

  Future<void> fetchSubCategories(String categoryId) async {
    subCategoryLoading = true;
    notifyListeners();

    final json = await ApiClient().get(
        "${ApiConstants.buyNowSubCategory}?categoryId=$categoryId");

    if (json != null && json["code"] == 200) {
      subCategories = BuyNowSubCategoryModel.fromJson(json).data;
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
        queryParams["searchData"] = Uri.encodeQueryComponent(search);
      }

      final uri = Uri.parse(ApiConstants.buyNowProducts)
          .replace(queryParameters: queryParams);

      final json = await ApiClient().get(uri.toString());

      if (currentRequestId != _productRequestId) return;

      if (json != null && json["code"] == 200) {
        _productData = ProductModel.fromJson(json).data!;
      }
    } catch (e) {
      if (currentRequestId != _productRequestId) return;
    }

    if (currentRequestId == _productRequestId) {
      productLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }
}