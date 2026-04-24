import 'package:flutter/material.dart';
import '../../../../core/api/api_service.dart';
import '../../../../core/common/toaster.dart';
import '../../../../core/constant/api_url.dart';


class BidPaymentProvider extends ChangeNotifier {

  bool isLoading = false;
  String? errorMessage;

  void _setLoading(bool value) {
    isLoading = value;
    notifyListeners();
  }

  Future<bool> createBidOrder({
    required BuildContext context,
    required int amount,
    required String auctionId,
    required String sellerId,
    String? productId,
    String? lotId,
  }) async {
    if (isLoading) return false;

    errorMessage = null;
    _setLoading(true);

    final Map<String, String> body = {
      "bidAmount": amount.toString(),
      "paymentType": "BID",
      "auctionId": auctionId,
      "sellerId": sellerId,
    };

    if (productId != null) {
      body["productId"] = productId;
    }

    if (lotId != null) {
      body["lotId"] = lotId;
    }

    try {
      final res = await ApiClient().post(
        ApiConstants.createOrder,
        body,
      );

      if (res['code'] == 200 || res['code'] == 201) {
        if (context.mounted) {
          showSnackBar(
            res['message'] ?? "Bid placed successfully",
            context,
            isSuccess: true,
          );
        }
        return true;
      } else {
        errorMessage = res['message'] ?? "Failed to place bid";

        if (context.mounted) {
          showSnackBar(
            errorMessage!,
            context,
            isError: true,
          );
        }
        return false;
      }
    } catch (e) {
      errorMessage = "Something went wrong";

      if (context.mounted) {
        showSnackBar(
          errorMessage!,
          context,
          isError: true,
        );
      }
      return false;
    } finally {
      _setLoading(false);
    }
  }

// Future<bool> createBidOrder({
//   required BuildContext context,
//   required int amount,
//   required String auctionId,
//   required String sellerId,
//   String? productId,
//   String? lotId,
// }) async
// {
//   if (isLoading) return false;
//
//   bool isSuccess = false;
//   errorMessage = null;
//
//   _setLoading(true);
//
//   final Map<String, String> body = {
//     "bidAmount": amount.toString(),
//     "paymentType": "BID",
//     "auctionId": auctionId,
//     "sellerId": sellerId,
//   };
//
//   if (productId != null) {
//     body["productId"] = productId;
//   }
//
//   if (lotId != null) {
//     body["lotId"] = lotId;
//   }
//
//   try {
//     await callPostApi(
//       ApiConstants.createOrder,
//       context,
//       body,
//       onSuccess: (res) {
//         if (res['code'] == 200 || res['code'] == 201) {
//           isSuccess = true;
//
//           showSnackBar(
//             res['message'] ?? "Bid placed successfully",
//             context,
//             isSuccess: true,
//           );
//         } else {
//           if (res['code'] == 400 || res['code'] == 500) {
//             errorMessage = res['message'] ?? "Failed to place bid";
//
//             showSnackBar(
//               errorMessage!,
//               context,
//               isError: true,
//             );
//           }
//         }
//       },
//     );
//   } catch (e) {
//     errorMessage = "Something went wrong";
//
//     showSnackBar(
//       errorMessage!,
//       context,
//       isError: true,
//     );
//   }
//
//   _setLoading(false);
//   return isSuccess;
// }}
}
// class BidPaymentProvider extends ChangeNotifier {
//
//   bool isLoading = false;
//   String? errorMessage;
//
//   void _setLoading(bool value) {
//     isLoading = value;
//     notifyListeners();
//   }
//
//   Future<String?> createBidOrder({
//     required BuildContext context,
//     required int amount,
//     required String auctionId,
//     required String sellerId,
//     String? productId,
//     String? lotId,
//   }) async {
//
//     String? createdOrderId;
//
//     _setLoading(true);
//
//     // 🔥 Build body dynamically
//     final Map<String, String> body = {
//       "bidAmount": amount.toString(),
//       "paymentType": "BID",
//       "auctionId": auctionId,
//       "sellerId": sellerId,
//     };
//
//     if (productId != null) {
//       body["productId"] = productId;
//     }
//
//     if (lotId != null) {
//       body["lotId"] = lotId;
//     }
//
//     await callPostApi(
//       ApiConstants.createOrder,
//       context,
//       body,
//       onSuccess: (res) {
//         if (res['code'] == 200 || res['code'] == 201) {
//           final orderData = res['data']['order'];
//           createdOrderId = orderData['id'];
//         } else {
//           errorMessage =
//               res['message'] ?? "Failed to create bid order";
//           showSnackBar(errorMessage!, context);
//         }
//       },
//     );
//
//     _setLoading(false);
//     return createdOrderId;
//   }
//
//   Future<bool> verifyBidPayment({
//     required BuildContext context,
//     required String orderId,
//   }) async
//   {
//
//     bool isSuccess = false;
//     _setLoading(true);
//
//     await callPostApi(
//       ApiConstants.verifyPayment,
//       context,
//       {
//         "orderId": orderId,
//         "paymentId": "1234567890",
//         "signature": "dsdsdasda",
//       },
//       onSuccess: (res) {
//         if (res['code'] == 200) {
//           showSnackBar( res['message'] ?? "Bid Payment Successful", context);
//           isSuccess = true;
//         } else {
//           showSnackBar(
//             res['message'] ?? "Verification failed",context,);
//         }
//       },
//     );
//
//     _setLoading(false);
//     return isSuccess;
//   }
//
//   // 🔥 COMPLETE BID PAYMENT FLOW
//   Future<bool> payForBid({
//     required BuildContext context,
//     required int amount,
//     required String auctionId,
//     required String sellerId,
//     String? productId,
//     String? lotId,
//   }) async {
//
//     final orderId = await createBidOrder(
//       context: context,
//       amount: amount,
//       auctionId: auctionId,
//       sellerId: sellerId,
//       productId: productId,
//       lotId: lotId,
//     );
//
//     if (orderId != null) {
//       return await verifyBidPayment(
//         context: context,
//         orderId: orderId,
//       );
//     }
//
//     return false;
//   }
// }