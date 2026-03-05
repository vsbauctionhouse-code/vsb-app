import 'package:flutter/material.dart';

import '../../../../../core/api/api_service.dart';
import '../../../../../core/constant/api_url.dart';
import '../model/userBid_model.dart';

class UserBidsProvider extends ChangeNotifier {

  bool isLoading = false;
  String? errorMessage;

  List<UserBid> bids = [];

  void _setLoading(bool value) {
    isLoading = value;
    notifyListeners();
  }

  Future<void> fetchUserBids({
    required String auctionId,
    required String type, // All, Winning, Losing
  }) async
  {

    _setLoading(true);
    errorMessage = null;

    try {
      final url = "${ApiConstants.userBids}?auctionId=$auctionId&type=$type";

      final jsonData = await callGetApi(url);

      if (jsonData == null) {
        errorMessage = "No response from server";
      }
      else if (jsonData['code'] == 200) {

        final response = UserBidResponse.fromJson(jsonData);

        bids = response.data;

      }
      else {
        errorMessage =
            jsonData['message'] ?? "Something went wrong";
      }

    } catch (e) {
      errorMessage = e.toString();
    }

    _setLoading(false);
  }
}