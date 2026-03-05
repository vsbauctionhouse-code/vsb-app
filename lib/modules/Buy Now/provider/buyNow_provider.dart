import 'package:flutter/material.dart';

import '../../../core/api/api_service.dart';
import '../../../core/constant/api_url.dart';
import '../model/buyNow_model.dart';

class BuyNowProvider extends ChangeNotifier {
  List<BuyNowItem> buyNowList = [];
  bool isLoading = false;
  String? errorMessage;

  void _setLoading(bool value) {
    isLoading = value;
    notifyListeners();
  }

  Future<void> fetchBuyNowList() async {
    _setLoading(true);
    errorMessage = null;

    try {
      final jsonData = await callGetApi(ApiConstants.buyNow);

      if (jsonData == null) {
        errorMessage = "No response from server";
      }
      else if (jsonData['code'] == 200) {
        final model = BuyNowResponse.fromJson(jsonData);
        buyNowList = model.data;
      }
      else {
        errorMessage =
            jsonData['message']?.toString() ?? "Failed to fetch buy now list";
      }
    } catch (e) {
      errorMessage = e.toString();
    }

    _setLoading(false);
  }

  void clearList() {
    buyNowList = [];
    errorMessage = null;
    notifyListeners();
  }
}