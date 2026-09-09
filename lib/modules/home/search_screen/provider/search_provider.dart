import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../../../core/api/api_service.dart';
import '../../../../core/constant/api_url.dart';
import '../model/search_model.dart';

ProductListResponse parseProductListResponse(Map<String, dynamic> json) {
  return ProductListResponse.fromJson(json);
}

class ProductListProvider extends ChangeNotifier {
  List<ProductItem> products = [];
  List<ProductItem> productsAuctions = [];

  bool isLoading = false;
  bool isListLoading = false;
  String? error;

  int currentPage = 1;
  int totalPage = 1;

  bool get canLoadMore => currentPage < totalPage;

  int _requestId = 0;

  Future<void> fetchProducts({
    String? search,
    bool isPagination = false,
    bool fromInit = false,
    int itemsPerPage = 10,
  }) async {
    final currentRequestId = ++_requestId;

    if (isPagination) {
      if (isListLoading || !canLoadMore) return;
    }

    final previousPage = currentPage;

    if (!isPagination) {
      currentPage = 1;
      totalPage = 1;
      products.clear();
      productsAuctions.clear();
    } else {
      currentPage++;
    }

    if (isPagination) {
      isListLoading = true;
      notifyListeners();
    } else if (fromInit) {
      isLoading = true;
      notifyListeners();
    } else {
      isLoading = true;
      notifyListeners();
    }

    error = null;

    try {
      final encodedSearch =
      search != null ? Uri.encodeQueryComponent(search.trim()) : "";

      final queryParams = <String, String>{
        'page': currentPage.toString(),
        'limit': itemsPerPage.toString(),
        'pageSize': itemsPerPage.toString(),
      };

      if (encodedSearch.isNotEmpty) {
        queryParams['searchData'] = encodedSearch;
      }

      final url = Uri.parse(ApiConstants.productList)
          .replace(queryParameters: queryParams)
          .toString();

      final json = await ApiClient().get(url);

      if (currentRequestId != _requestId) return;

      if (json != null && json['code'] == 200) {
        final response = await compute(
          parseProductListResponse,
          Map<String, dynamic>.from(json),
        );

        totalPage = response.data.totalPage;

        if (isPagination) {
          products.addAll(response.data.buyNow);
          productsAuctions.addAll(response.data.auction);
        } else {
          products = List.from(response.data.buyNow);
          productsAuctions = List.from(response.data.auction);
        }
      } else {
        currentPage = previousPage;
        error = json?["message"] ?? "Failed to load products.";
      }
    } catch (e) {
      if (currentRequestId != _requestId) return;
      currentPage = previousPage;
      error = e.toString();
    } finally {
      if (currentRequestId == _requestId) {
        isLoading = false;
        isListLoading = false;
        notifyListeners();
      }
    }
  }

  Future<void> refreshProducts({String? search}) async {
    currentPage = 1;
    totalPage = 1;
    await fetchProducts(search: search, isPagination: false, fromInit: true);
  }

  Future<void> loadMoreProducts({String? search}) async {
    await fetchProducts(search: search, isPagination: true, fromInit: false);
  }
}