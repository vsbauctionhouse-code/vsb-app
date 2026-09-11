import 'package:flutter/material.dart';

import '../../../../../core/api/api_service.dart';
import '../../../../../core/constant/api_url.dart';
import '../../../../auctions/live_auction/bid_auction/model/user_bid_model.dart';


class UserBidsProvider extends ChangeNotifier {

  bool isLoading = false;
  String? errorMessage;

  List<UserBid> bids = [];
  List<String> auctionIds = [];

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

      final jsonData = await ApiClient().get(url);
      // final jsonData = await callGetApi(url);

      if (jsonData == null) {
        errorMessage = "No bids Available";
      }
      else if (jsonData['code'] == 200) {

        final response = UserBidsData.fromJson(jsonData['data']);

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


  Future<void> fetchAuctionIds() async {

    _setLoading(true);
    errorMessage = null;

    try {

      final jsonData = await ApiClient().get(ApiConstants.userAuctionIds);
      // final jsonData = await callGetApi(ApiConstants.userAuctionIds);

      if (jsonData == null) {
        errorMessage = "No response from server";
      }
      else if (jsonData['code'] == 200) {

        List list = jsonData['data'];

        auctionIds = List<String>.from(list);

      }
      else {
        errorMessage = jsonData['message'] ?? "Something went wrong";
      }

    } catch (e) {
      errorMessage = e.toString();
    }

    _setLoading(false);
  }

  Future<void> fetchUserBidsForAllAuctions({
    required List<String> auctionIds,
    required String type,
  }) async {

    _setLoading(true);
    errorMessage = null;

    try {

      List<UserBid> allBids = [];

      for (String auctionId in auctionIds) {

        final url = "${ApiConstants.userBids}?auctionId=$auctionId&type=$type";
        final jsonData = await ApiClient().get(url);
        // final jsonData = await callGetApi(url);

        if (jsonData != null && jsonData['code'] == 200) {
          final response = UserBidsData.fromJson(jsonData['data']);
          allBids.addAll(response.data);
        }
      }

      bids = allBids;

    } catch (e) {
      errorMessage = e.toString();
    }

    _setLoading(false);
  }
}
