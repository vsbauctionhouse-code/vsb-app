import 'package:flutter/material.dart';

import '../../../core/api/api_service.dart';
import '../../../core/common/toaster.dart';
import '../../../core/constant/api_url.dart';
import '../model/lot_follow_model.dart';
import '../model/product_follow_model.dart';

class FollowProvider extends ChangeNotifier {

  List<FollowProduct> followedProducts = [];
  List<FollowLot> followedLots = [];


  bool isLoading = false;
  String? error;

  void _setLoading(bool value) {
    isLoading = value;
    notifyListeners();
  }

  Future<void> fetchFollowList(String type) async {

    _setLoading(true);

    final json = await callGetApi(
      "${ApiConstants.followList}?type=$type",
    );

    if (json != null && json['code'] == 200) {

      if (type == "product") {

        followedProducts =
            FollowProductModel.fromJson(json).data;

      } else if (type == "lot") {

        followedLots =
            FollowLotModel.fromJson(json).data;
      }

    } else {
      error = json?["message"];
    }

    _setLoading(false);
  }

  Future<void> toggleFollow({
    required BuildContext context,
    String? productId,
    String? lotId,
  }) async
  {

    Map<String, String> body = {};

    if (productId != null) {
      body["productId"] = productId;
    }

    if (lotId != null) {
      body["lotId"] = lotId;
    }

    await callPostApi(
      ApiConstants.follow,
      context,
      body,
      onSuccess: (json) {

        if (json["code"] == 200 || json["code"] == 201) {

          /// refresh list
          if (productId != null) {
            fetchFollowList("product");
          }

          if (lotId != null) {
            fetchFollowList("lot");
          }

        } else {
          showSnackBar(json["message"], context);
        }

      },
    );
  }

  bool isFollowingProduct(String productId) {
    return followedProducts.any((e) => e.id == productId);
  }

  bool isFollowingLot(String lotId) {
    return followedLots.any((e) => e.id == lotId);
  }
}