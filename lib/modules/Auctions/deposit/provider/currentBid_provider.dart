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
    String? productId, String?
    lotId, })
  async {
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
        errorMessage = "No response";
      }
      else if (jsonData['code'] == 200) {
        final model = CurrentBidResponse.fromJson(jsonData);
        currentBid = model.data?.currentBid ?? 0;
      } else {
    errorMessage = jsonData['message']?.toString() ?? "Something went wrong";
      }
    }
    catch (e) {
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

// class CurrentBidProvider extends ChangeNotifier {
//   int currentBid = 0;
//   bool isLoading = false;
//   String? errorMessage;
//
//   void _setLoading(bool value) {
//     isLoading = value;
//     notifyListeners();
//   }
//
//   /// 🔥 FETCH CURRENT BID (SOCKET ACK)
//   Future<void> fetchCurrentBid({
//     required String auctionId,
//     String? productId,
//     String? lotId,
//   }) async {
//     _setLoading(true);
//     errorMessage = null;
//
//     bool responseReceived = false; // 🔥 TRACK
//
//     try {
//       await SocketService().getCurrentBid(
//         auctionId: auctionId,
//         productId: productId,
//         lotId: lotId,
//         onSuccess: (response) async {
//           await SocketService().getCurrentBid(
//             auctionId: auctionId,
//             productId: productId,
//             lotId: lotId,
//             onSuccess: (response) {
//               responseReceived = true; // ✅ FIX
//
//               if (response["status"] == 200) {
//                 final bidData = response["currentBid"];
//                 final amount = bidData?["amount"];
//
//                 if (amount is int) {
//                   currentBid = amount;
//                 } else if (amount is double) {
//                   currentBid = amount.toInt();
//                 } else if (amount is String) {
//                   currentBid = int.tryParse(amount) ?? 0;
//                 } else {
//                   currentBid = 0;
//                 }
//
//                 notifyListeners();
//               } else {
//                 errorMessage = response["message"] ?? "Failed to fetch bid";
//                 notifyListeners();
//               }
//
//               _setLoading(false);
//             },
//           );
//         },
//       );
//       await Future.delayed(Duration(seconds: 5));
//
//       if (!responseReceived) {
//         errorMessage = "No response from server";
//         _setLoading(false);
//       }
//
//     } catch (e) {
//       errorMessage = e.toString();
//       _setLoading(false);
//     }
//   }
//
//   /// 🔥 LIVE UPDATE FROM SOCKET (REAL-TIME)
//   void updateLiveBid(dynamic amount) {
//     if (amount == null) return;
//
//     if (amount is int) {
//       currentBid = amount;
//     } else if (amount is double) {
//       currentBid = amount.toInt();
//     } else if (amount is String) {
//       currentBid = int.tryParse(amount) ?? currentBid;
//     }
//
//     notifyListeners();
//   }
//
//   /// 🔥 START LISTENING (REAL-TIME)
//   void startListening(String productId) {
//     SocketService().onBidUpdate((data) {
//       if (data["productId"] == productId) {
//         updateLiveBid(data["amount"]);
//       }
//     });
//   }
//
//   /// 🔥 STOP LISTENING
//   void stopListening() {
//     SocketService().removeBidUpdateListener();
//   }
//
//   /// 🔥 RESET
//   void clearBid() {
//     currentBid = 0;
//     errorMessage = null;
//     notifyListeners();
//   }
// }
//     }
//   }