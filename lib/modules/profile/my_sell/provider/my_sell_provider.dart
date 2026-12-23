import 'package:flutter/material.dart';
import '../../../../core/api/api_service.dart';
import '../../../../core/constant/api_url.dart';
import '../../../../core/network/api_helper.dart';
import '../model/my_sell_model.dart';

class MySellProvider extends ChangeNotifier {
  static const int _limit = 10;

  List<MySellItem> items = [];
  bool isLoading = true;
  bool isLoadingMore = false;
  String? errorMessage;

  int _page = 1;
  int _totalPages = 1;
  bool get hasMore => _page < _totalPages;

  /// Clears old data before the screen is first drawn.
  void reset() {
    items = [];
    isLoading = true;
    isLoadingMore = false;
    errorMessage = null;
    _page = 1;
    _totalPages = 1;
  }

  Future<void> fetchMySell() async {
    reset();
    notifyListeners();
    try {
      final response = await _getPage(1);
      items = response.items;
      _totalPages = response.totalPages;
    } catch (e) {
      developerPrint(e);
      errorMessage = 'Something went wrong. Please try again.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMore() async {
    if (isLoading || isLoadingMore || !hasMore) return;
    isLoadingMore = true;
    notifyListeners();
    try {
      final response = await _getPage(_page + 1);
      items = [...items, ...response.items];
      _page++;
      _totalPages = response.totalPages;
    } catch (e) {
      developerPrint(e);
    } finally {
      isLoadingMore = false;
      notifyListeners();
    }
  }

  Future<MySellResponse> _getPage(int page) async {
    final json = await ApiClient()
        .get('${ApiConstants.mySell}?page=$page&limit=$_limit');
    return MySellResponse.fromJson(json);
  }
}
