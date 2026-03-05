import 'package:flutter/material.dart';
import '../../../../core/api/api_service.dart';

import '../../../../core/constant/api_url.dart';
import '../model/currentBid_model.dart';

class CurrentBidProvider extends ChangeNotifier {
  int currentBid = 0;
  bool isLoading = false;
  String? errorMessage;

  void _setLoading(bool value) {
    isLoading = value;
    notifyListeners();
  }

  Future<void> fetchCurrentBid({
  required String auctionId,
  String? productId,
  String? lotId,

  }) async
  {
    _setLoading(true);
    errorMessage = null;

    try {
      String url = "${ApiConstants.currentBid}?auctionId=$auctionId";

      if (productId != null) {
        url += "&productId=$productId";
      }

      if (lotId != null) {
        url += "&lotId=$lotId";
      }

      final jsonData = await callGetApi(url);

      if (jsonData == null) {
        errorMessage = "No response from server";
      } else if (jsonData['code'] == 200) {
        final model = CurrentBidResponse.fromJson(jsonData);
        currentBid = model.data?.currentBid ?? 0;
      } else {
        /// ✅ FIXED ERROR MESSAGE ISSUE
        errorMessage = jsonData['message']?.toString() ?? "Something went wrong";
      }
    } catch (e) {
      errorMessage = e.toString();
    }

    _setLoading(false);
  }

  void clearBid() {
    currentBid = 0;
    errorMessage = null;
    notifyListeners();
  }

  }
