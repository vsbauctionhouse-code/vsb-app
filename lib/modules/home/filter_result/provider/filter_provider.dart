import 'package:flutter/material.dart';

import '../../../../core/api/api_service.dart';
import '../../../../core/constant/api_url.dart';
import '../model/filter_model.dart';

class FilterProvider extends ChangeNotifier {
  bool isLoading = false;
  String? error;

  List<FilterProduct> products = [];

  void _setLoading(bool value) {
    isLoading = value;
    notifyListeners();
  }

  Future<void> fetchFilteredProducts({
    required Map<String, dynamic> filters,
    bool isLiveAuction = false,
  }) async {
    _setLoading(true);
    error = null;

    try {
      debugPrint("Filter Body -> $filters");

      final url = isLiveAuction
          ? "${ApiConstants.auctionFilter}?auctionId=${filters['auctionId']}"
          : ApiConstants.filter;

      final jsonData = await ApiClient().post(url, filters);

      if (jsonData["code"] == 200) {
        final response = FilterProductResponse.fromJson(jsonData);
        products = response.data;
      } else {
        error = jsonData["message"];
      }
    } catch (e) {
      error = e.toString();
    } finally {
      _setLoading(false);
    }
  }
}
