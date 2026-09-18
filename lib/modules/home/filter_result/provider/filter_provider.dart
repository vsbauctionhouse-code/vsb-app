import 'dart:convert';
import 'package:Galleria/core/network/api_helper.dart';
import 'package:flutter/material.dart';

import '../../../../core/api/api_service.dart';
import '../../../../core/constant/api_url.dart';
import '../model/filter_model.dart';

class FilterProvider extends ChangeNotifier {
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _filterListLoading = false;
  bool get filterListLoading => _filterListLoading;

  String? _error;
  String? get error => _error;

  List<FilterProduct> products = [];

  int currentPage = 1;
  int totalPage = 1;

  bool get canLoadMore {
    return currentPage < totalPage;
  }

  Future<void> fetchFilteredProducts({
    required Map<String, dynamic> filters,
    bool isLiveAuction = false,
    bool isPagination = false,
    bool fromInit = false,
    int pageSize = 10,
  }) async {
    if (isPagination) {
      if (_filterListLoading || !canLoadMore) return;
    }

    final previousPage = currentPage;

    if (!isPagination) {
      currentPage = 1;
      totalPage = 1;
      products.clear();
    } else {
      currentPage++;
    }

    if (isPagination) {
      _filterListLoading = true;
      notifyListeners();
    }

    if (fromInit) {
      _isLoading = true;
      notifyListeners();
    }

    _error = null;

    try {
      final List<String> queryParts = [];

      filters.forEach((key, value) {
        if (value == null) return;

        if (value is List) {
          if (value.isNotEmpty) {
            String encodedList;

            if (key == 'categoryId' || key == 'subCategoryId') {
              encodedList = '[${value.join(',')}]';
            } else {
              encodedList = jsonEncode(value).replaceAll('"', '%22');
            }

            queryParts.add('$key=$encodedList');
          }
        } else {
          queryParts.add('$key=$value');
        }
      });

      queryParts.add('currentPage=$currentPage');
      queryParts.add('pageSize=$pageSize');

      final baseUrl = isLiveAuction
          ? ApiConstants.auctionFilter
          : ApiConstants.filter;

      final finalUrl = "$baseUrl?${queryParts.join('&')}";

      developerPrint("Filter Request GET URL -> $finalUrl");

      final jsonData = await ApiClient().get(finalUrl);

      if (jsonData == null) {
        currentPage = previousPage;
        _error = 'No products available.';
        return;
      }

      final parsedResponse = FilterProductResponse.fromJson(jsonData);

      if (parsedResponse.code != 200) {
        currentPage = previousPage;
        _error = parsedResponse.message.isNotEmpty
            ? parsedResponse.message
            : 'Failed to fetch products.';
        return;
      }

      final filterData = parsedResponse.data;

      if (filterData == null || filterData.data.isEmpty) {
        currentPage = previousPage;
        if (!isPagination) {
          products.clear();
        }

        if (products.isEmpty) {
          _error = 'No products found.';
        }
        return;
      }

      totalPage = filterData.totalPages;

      if (isPagination) {
        products.addAll(filterData.data);
      } else {
        products = List<FilterProduct>.from(filterData.data);
      }

      _error = null;

      debugPrint(
        "Filter Pagination -> currentPage: $currentPage | totalPage: $totalPage | products: ${products.length}",
      );
    } catch (e) {
      currentPage = previousPage;
      debugPrint("Filter API Error -> $e");
      _error = 'Something went wrong. Please try again.';
    } finally {
      _filterListLoading = false;
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshFilteredProducts({
    required Map<String, dynamic> filters,
    bool isLiveAuction = false,
    int pageSize = 10,
  }) async {
    currentPage = 1;
    totalPage = 1;
    products.clear();

    await fetchFilteredProducts(
      filters: filters,
      isLiveAuction: isLiveAuction,
      isPagination: false,
      fromInit: true,
      pageSize: pageSize,
    );
  }

  Future<void> loadMoreFilteredProducts({
    required Map<String, dynamic> filters,
    bool isLiveAuction = false,
    int pageSize = 10,
  }) async {
    await fetchFilteredProducts(
      filters: filters,
      isLiveAuction: isLiveAuction,
      isPagination: true,
      fromInit: false,
      pageSize: pageSize,
    );
  }
}