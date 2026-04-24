import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:provider/provider.dart';

import '../../../core/api/api_service.dart';
import '../../../core/common/navigation.dart';
import '../../../core/common/toaster.dart';
import '../../../core/constant/api_url.dart';
import '../../authentication/hive_local_storage/cart_item.dart';
import '../../bag/provider/cart_provider.dart';
import '../../home/home_screen/page/home_screen.dart';
import '../model/buy_now_model.dart';

class BuyNowProvider extends ChangeNotifier {
  List<BuyNowItem> buyNowList = [];
  bool isLoading = false;

  bool _isPurchasing = false;
  bool get isPurchasing => _isPurchasing;

  String? errorMessage;

  int _buyNowRequestId = 0;

  void _setLoading(bool value) {
    isLoading = value;
    notifyListeners();
  }

  void _setPurchasing(bool value) {
    _isPurchasing = value;
    notifyListeners();
  }

  Future<void> fetchBuyNowList({String? search}) async {
    final currentRequestId = ++_buyNowRequestId;

    _setLoading(true);
    errorMessage = null;

    try {
      final encodedSearch =
      search != null ? Uri.encodeQueryComponent(search) : "";

      final url =
          "${ApiConstants.buyNow}"
          "${encodedSearch.isNotEmpty ? "?searchData=$encodedSearch" : ""}";

      final jsonData = await ApiClient().get(url);

      if (currentRequestId != _buyNowRequestId) return;

      if (jsonData == null) {
        errorMessage = "No products available";
        buyNowList = [];
        _setLoading(false);
        return;
      }

      if (jsonData['code'] == 200) {
        final model = BuyNowResponse.fromJson(jsonData);
        buyNowList = model.data;
      } else {
        errorMessage = jsonData['message']?.toString() ??
            "Failed to fetch buy now list";
        buyNowList = [];
      }
    } catch (e) {
      if (currentRequestId != _buyNowRequestId) return;

      if (e.toString().contains('SocketException')) {
        errorMessage =
        "Unable to connect to server. Please check your internet.";
      } else {
        errorMessage = "Something went wrong. Please try again.";
      }

      buyNowList = [];
      debugPrint("BuyNow Error: $e");
    }

    if (currentRequestId == _buyNowRequestId) {
      _setLoading(false);
    }
  }

  void clearList() {
    buyNowList = [];
    errorMessage = null;
    notifyListeners();
  }

  Future<void> purchaseBuyNow({
    required BuildContext context,
    required List<String> productIds,
    required String addressId,
  }) async
  {
    _setPurchasing(true);

    final body = {
      "productId": productIds,
      "addressId": addressId,
      "deliveryType": "delivery"
    };

    try {
      final json = await ApiClient().post(
        ApiConstants.purchaseBuyNow,
        body,
      );

      if (json["code"] == 200) {
        String orderId = json["data"]["orderId"];

        await verifyOrder(
          context: context,
          orderId: orderId,
        );
      } else {
        if (context.mounted) {
          showSnackBar(json["message"], context);
        }
        _setPurchasing(false);
      }
    } catch (e) {
      _setPurchasing(false);

      if (context.mounted) {
        showSnackBar("Something went wrong", context);
      }
    }
  }
  // Future<void> purchaseBuyNow({
  //   required BuildContext context,
  //   required List<String> productIds,
  //   required String addressId,
  // }) async
  // {
  //
  //   _setPurchasing(true);
  //
  //   Map<String, dynamic> body = {
  //     "productId": productIds,
  //     "addressId": addressId,
  //     "deliveryType": "delivery"
  //   };
  //
  //   await callPostApi(
  //     ApiConstants.purchaseBuyNow,
  //     context, body,
  //     onSuccess: (json) {
  //
  //       if (json["code"] == 200) {
  //
  //         String orderId = json["data"]["orderId"];
  //
  //         verifyOrder(
  //           context: context,
  //           orderId: orderId,
  //         );
  //
  //       } else {
  //         showSnackBar(json["message"], context);
  //         _setPurchasing(false);
  //       }
  //
  //     },
  //   );
  // }

  Future<void> verifyOrder({
    required BuildContext context,
    required String orderId,
  }) async
  {
    final body = {
      "razorpay_order_id": orderId,
      "razorpay_payment_id": "pay_test123456",
      "razorpay_signature": "test_signature_123"
    };

    try {
      final json = await ApiClient().post(
        ApiConstants.verifyOrder,
        body,
      );

      _setPurchasing(false);

      if (json["code"] == 200 || json["code"] == 201) {

        Hive.box<CartItem>('cartBox').clear();

        /// ✅ 2. CLEAR CART PROVIDER (IMPORTANT FIX)
        context.read<CartProvider>().clearCart();

        if (context.mounted) {
          showSnackBar(
            "Order placed successfully",
            context,
            isSuccess: true,
          );
          replaceScreen(context, const HomeScreen());
        }
      } else {
        if (context.mounted) {
          showSnackBar(json["message"], context);
        }
      }
    } catch (e) {
      _setPurchasing(false);

      if (context.mounted) {
        showSnackBar("Verification failed", context);
      }
    }
  }
  // Future<void> verifyOrder({
  //   required BuildContext context,
  //   required String orderId,
  // }) async
  // {
  //
  //   Map<String, String> body = {
  //     "razorpay_order_id": orderId,
  //     "razorpay_payment_id": "pay_test123456",
  //     "razorpay_signature": "test_signature_123"
  //   };
  //
  //   await callPostApi(
  //     ApiConstants.verifyOrder,
  //     context,
  //     body,
  //     onSuccess: (json) {
  //
  //       _setPurchasing(false);
  //
  //       if (json["code"] == 200 || json["code"] == 201) {
  //
  //         Hive.box<CartItem>('cartBox').clear();
  //
  //         if (context.mounted) {
  //           showSnackBar("Order placed successfully", context,isSuccess: true);
  //           replaceScreen(context, const HomeScreen());
  //         }
  //
  //       } else {
  //         showSnackBar(json["message"], context);
  //       }
  //
  //     },
  //   );
  // }
}