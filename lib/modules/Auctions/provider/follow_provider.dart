import 'package:Galleria/core/network/api_helper.dart';
import 'package:flutter/material.dart';

import '../../../core/api/api_service.dart';
import '../../../core/common/toaster.dart';
import '../../../core/constant/api_url.dart';
import '../model/lot_follow_model.dart';
import '../model/product_follow_model.dart';

class FollowProvider extends ChangeNotifier {

  List<FollowProduct> followedProducts = [];
  List<FollowLot> followedLots = [];

  List<String> followedAuctions = [];

  bool isLoading = false;
  String? error;

  void _setLoading(bool value) {
    isLoading = value;
    notifyListeners();
  }

  int _followRequestId = 0;

  Future<void> fetchFollowList(
      String auctionId,
      String type, {
        String? search,
      }) async {
    final currentRequestId = ++_followRequestId;

    // Clear previous auction data immediately
    if (type == "product") {
      followedProducts.clear();
    } else if (type == "lot") {
      followedLots.clear();
    }

    _setLoading(true);
    error = null;

    try {
      final encodedSearch =
      search != null ? Uri.encodeQueryComponent(search) : "";

      final url =
          "${ApiConstants.followList}?auctionId=$auctionId&type=$type"
          "${encodedSearch.isNotEmpty ? "&searchData=$encodedSearch" : ""}";

      final json = await ApiClient().get(url);

      if (currentRequestId != _followRequestId) return;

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
    } catch (e) {
      if (currentRequestId != _followRequestId) return;
      error = e.toString();
    }

    if (currentRequestId == _followRequestId) {
      _setLoading(false);
    }
  }

  // Future<void> fetchFollowList(String auctionId, String type, {String? search,}) async {
  //
  //   final currentRequestId = ++_followRequestId;
  //
  //   _setLoading(true);
  //   error = null;
  //
  //   try {
  //     final encodedSearch = search != null ? Uri.encodeQueryComponent(search) : "";
  //
  //     final url =
  //         "${ApiConstants.followList}?auctionId=$auctionId&type=$type"
  //         "${encodedSearch.isNotEmpty ? "&searchData=$encodedSearch" : ""}";
  //
  //     final json = await ApiClient().get(url);
  //
  //     if (currentRequestId != _followRequestId) return;
  //
  //     if (json != null && json['code'] == 200) {
  //       if (type == "product") {
  //         followedProducts =
  //             FollowProductModel.fromJson(json).data;
  //       } else if (type == "lot") {
  //         followedLots =
  //             FollowLotModel.fromJson(json).data;
  //       }
  //     } else {
  //       error = json?["message"];
  //     }
  //   } catch (e) {
  //     if (currentRequestId != _followRequestId) return;
  //     error = e.toString();
  //   }
  //
  //   if (currentRequestId == _followRequestId) {
  //     _setLoading(false);
  //   }
  // }

  Future<void> toggleFollow({
    required BuildContext context,
    String? productId,
    String? lotId,
    String? auctionId,
  }) async
  {
    bool wasFollowing = false;

    /// -------- OPTIMISTIC UPDATE --------
    if (productId != null) {
      wasFollowing = isFollowingProduct(productId);

      if (wasFollowing) {
        followedProducts.removeWhere((e) => e.id == productId);
      } else {
        followedProducts.add(
          FollowProduct(
            id: productId,
            productName: '',
            estimatePrice: 0,
              currentBid: 0,
            productPhotos: [],
            reservePrice: "",
              isFollow: false
          ),
        );
      }
    }

    if (lotId != null) {
      wasFollowing = isFollowingLot(lotId);

      if (wasFollowing) {
        followedLots.removeWhere((e) => e.id == lotId);
      } else {
        followedLots.add(
          FollowLot(
            id: lotId,
            lotName: '',
            lotImage: '',
            estimatePrice: 0,
              currentBid: 0,
            reservePrice: ""
          ),
        );
      }
    }

    notifyListeners();

    /// -------- API CALL --------
    final Map<String, String> body = {};

    if (productId != null) body["productId"] = productId;
    if (lotId != null) body["lotId"] = lotId;
    if (auctionId != null) body["auctionId"] = auctionId;

    try {
      final json = await ApiClient().post(
        ApiConstants.follow,
        body,
      );

      if (json["code"] != 200 && json["code"] != 201) {

        if (productId != null) {
          if (wasFollowing) {
            followedProducts.add(
              FollowProduct(
                id: productId,
                productName: '',
                estimatePrice: 0,
                  currentBid: 0,
                productPhotos: [],
                reservePrice: "", isFollow: false
              ),
            );
          } else {
            followedProducts.removeWhere((e) => e.id == productId);
          }
        }

        if (lotId != null) {
          if (wasFollowing) {
            followedLots.add(
              FollowLot(
                id: lotId,
                lotName: '',
                lotImage: '',
                estimatePrice: 0,
                  currentBid: 0,
                  reservePrice: ""
              ),
            );
          } else {
            followedLots.removeWhere((e) => e.id == lotId);
          }
        }

        notifyListeners();

        if (context.mounted) {
          showSnackBar(json["message"], context);
        }
      }
    } catch (e) {
      if (productId != null) {
        if (wasFollowing) {
          followedProducts.add(
            FollowProduct(
              id: productId,
              productName: '',
              estimatePrice: 0,
                currentBid: 0,
              productPhotos: [],reservePrice: "",
                isFollow: false
            ),
          );
        } else {
          followedProducts.removeWhere((e) => e.id == productId);
        }
      }

      if (lotId != null) {
        if (wasFollowing) {
          followedLots.add(
            FollowLot(
              id: lotId,
              lotName: '',
              lotImage: '',
              estimatePrice: 0,
                currentBid: 0,
                reservePrice: ""
            ),
          );
        } else {
          followedLots.removeWhere((e) => e.id == lotId);
        }
      }

      notifyListeners();

      if (context.mounted) {
        showSnackBar("Something went wrong", context);
      }
    }
  }

  bool isFollowingProduct(String productId) {
    return followedProducts.any((e) => e.id == productId);
  }

  bool isFollowingLot(String lotId) {
    return followedLots.any((e) => e.id == lotId);
  }

  Future<void> toggleFollowAuction({
    required BuildContext context,
    required String auctionId,
  }) async {
    
    developerPrint("BEFORE: $followedAuctions");

    bool wasFollowing = followedAuctions.contains(auctionId);

    if (wasFollowing) {
      followedAuctions.remove(auctionId);
    } else {
      followedAuctions.add(auctionId);
    }

    developerPrint("AFTER: $followedAuctions");

    notifyListeners();

    try {
      final json = await ApiClient().post(
        ApiConstants.followAuction,
        {
          "auctionId": auctionId,
        },
      );

      debugPrint("API RESPONSE: $followedAuctions");

      if (json["code"] != 200 && json["code"] != 201) {
        /// ❌ REVERT IF FAILED
        if (wasFollowing) {
          followedAuctions.add(auctionId);
        } else {
          followedAuctions.remove(auctionId);
        }

        notifyListeners();

        if (context.mounted) {
          showSnackBar(json["message"] ?? "Failed", context);
        }
      }
    } catch (e) {
      debugPrint("FOLLOW ERROR: $followedAuctions");
      if (wasFollowing) {
        followedAuctions.add(auctionId);
      } else {
        followedAuctions.remove(auctionId);
      }

      notifyListeners();

      if (context.mounted) {
        showSnackBar("Something went wrong", context);
      }
    }
  }


  bool isFollowingAuction(String auctionId) {
    return followedAuctions.contains(auctionId);
  }

}