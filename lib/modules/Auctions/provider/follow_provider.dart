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

    final json = await ApiClient().get(
    // final json = await callGetApi(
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
    String? auctionId,
  }) async {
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
            productPhotos: [],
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
          ),
        );
      }
    }

    notifyListeners(); // 🔥 instant UI update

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
        /// ❌ REVERT CHANGES (rollback)
        if (productId != null) {
          if (wasFollowing) {
            followedProducts.add(
              FollowProduct(
                id: productId,
                productName: '',
                estimatePrice: 0,
                productPhotos: [],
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
      /// ❌ ALSO REVERT IF API FAILS
      if (productId != null) {
        if (wasFollowing) {
          followedProducts.add(
            FollowProduct(
              id: productId,
              productName: '',
              estimatePrice: 0,
              productPhotos: [],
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
  // Future<void> toggleFollow({
  //   required BuildContext context,
  //   String? productId,
  //   String? lotId,
  //   String? auctionId,
  // }) async
  // {
  //
  //   bool wasFollowing = false;
  //
  //   /// -------- OPTIMISTIC UPDATE --------
  //   if (productId != null) {
  //     wasFollowing = isFollowingProduct(productId);
  //
  //     if (wasFollowing) {
  //       followedProducts.removeWhere((e) => e.id == productId);
  //     } else {
  //       followedProducts.add(
  //         FollowProduct(
  //           id: productId,
  //           productName: '',
  //           estimatePrice: 0,
  //           productPhotos: [],
  //         ),
  //       );
  //     }
  //   }
  //
  //   if (lotId != null) {
  //     wasFollowing = isFollowingLot(lotId);
  //
  //     if (wasFollowing) {
  //       followedLots.removeWhere((e) => e.id == lotId);
  //     } else {
  //       followedLots.add(
  //         FollowLot(
  //           id: lotId,
  //           lotName: '',
  //           lotImage: '',
  //           estimatePrice: 0
  //         ),
  //       );
  //     }
  //   }
  //
  //   notifyListeners(); // 🔥 UI updates instantly
  //
  //   /// -------- API CALL --------
  //   Map<String, String> body = {};
  //
  //   if (productId != null) body["productId"] = productId;
  //   if (lotId != null) body["lotId"] = lotId;
  //   if (auctionId != null) body["auctionId"] = auctionId;
  //
  //   await callPostApi(
  //     ApiConstants.follow,
  //     context,
  //     body,
  //     onSuccess: (json) {
  //
  //       if (json["code"] != 200 && json["code"] != 201) {
  //
  //         if (productId != null) {
  //           if (wasFollowing) {
  //             followedProducts.add(
  //               FollowProduct(
  //                 id: productId,
  //                 productName: '',
  //                 estimatePrice: 0,
  //                 productPhotos: [],
  //               ),
  //             );
  //           } else {
  //             followedProducts.removeWhere((e) => e.id == productId);
  //           }
  //         }
  //
  //         if (lotId != null) {
  //           if (wasFollowing) {
  //             followedLots.add(
  //               FollowLot(
  //                 id: lotId,
  //                 lotName: '',
  //                 lotImage: '',
  //                 estimatePrice: 0
  //               ),
  //             );
  //           } else {
  //             followedLots.removeWhere((e) => e.id == lotId);
  //           }
  //         }
  //
  //         notifyListeners();
  //         showSnackBar(json["message"], context);
  //       }
  //     },
  //   );
  // }

  bool isFollowingProduct(String productId) {
    return followedProducts.any((e) => e.id == productId);
  }

  bool isFollowingLot(String lotId) {
    return followedLots.any((e) => e.id == lotId);
  }
}