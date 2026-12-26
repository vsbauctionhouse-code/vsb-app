import 'package:flutter/material.dart';
import '../../../../core/api/api_service.dart';
import '../../../../core/constant/api_url.dart';
import '../../../../socket/socket_service/socket_service.dart';
import '../model/current_bid_model.dart';

class CurrentBidProvider extends ChangeNotifier {
  int currentBid = 0;
  bool isLoading = false;
  String? errorMessage;

  bool _socketInitialized = false;


  final SocketService _socketService = SocketService();

  void _setLoading(bool value) {
    isLoading = value;
    notifyListeners();
  }

  void initSocket({
    required String auctionId,
    required String productId,
    String? lotId,
  }) {
    if (_socketInitialized) return; // ✅ prevent duplicate init

    _socketInitialized = true;

    _socketService.connect();

    _socketService.joinBidRoom(
      auctionId: auctionId,
      productId: productId,
      lotId: lotId,
    );

    _socketService.onNewBid((data) {
      print("💰 Live Bid: $data");

      final newBid = data['data'];

      if (newBid != null) {
        final parsedBid = newBid is int
            ? newBid
            : int.tryParse(newBid.toString()) ?? 0;

        /// ✅ prevent unnecessary rebuild
        if (parsedBid != currentBid) {
          currentBid = parsedBid;
          notifyListeners();
        }
      }
    });

    _socketService.onRefresh((_) {
      print("🔄 Refresh triggered");

      /// ✅ ONLY API CALL (NO RE-INIT SOCKET)
      fetchCurrentBidWithoutSocket(
        auctionId: auctionId,
        productId: productId,
        lotId: lotId,
      );
    });
  }



  Future<void> fetchCurrentBid({
    required String auctionId,
    String? productId,
    String? lotId,
  }) async {
    _setLoading(true);
    errorMessage = null;

    try {
      String url = "${ApiConstants.currentBid}?auctionId=$auctionId";

      if (productId != null) url += "&productId=$productId";
      if (lotId != null) url += "&lotId=$lotId";


      final jsonData = await ApiClient().get(url);
      // final jsonData = await callGetApi(url);

      if (jsonData == null) {
        errorMessage = "No response";
      } else if (jsonData['code'] == 200) {
        print(jsonData);
        final model = CurrentBidResponse.fromJson(jsonData);
        currentBid = model.data?.currentBid ?? 0;

        /// 🔥 AFTER API → START SOCKET
        initSocket(
          auctionId: auctionId,

          productId: productId ?? "",
          lotId: lotId,
        );
      } else {
        errorMessage =
            jsonData['message']?.toString() ?? "Something went wrong";
      }
    } catch (e) {
      errorMessage = e.toString();
    }

    _setLoading(false);
  }


  /// Returns true when the server answered with the current bid.
  Future<bool> fetchCurrentBidWithoutSocket({
    required String auctionId,
    String? productId,
    String? lotId,
  }) async {
    try {
      String url = "${ApiConstants.currentBid}?auctionId=$auctionId";

      if (productId != null) url += "&productId=$productId";
      if (lotId != null) url += "&lotId=$lotId";


      final jsonData = await ApiClient().get(url);
      // final jsonData = await callGetApi(url);

      if (jsonData != null && jsonData['code'] == 200) {
        final model = CurrentBidResponse.fromJson(jsonData);
        currentBid = model.data?.currentBid ?? 0;
        notifyListeners();
        return true;
      }
    } catch (e) {
      print("Refresh API error: $e");
    }
    return false;
  }
  /// CLEANUP
  void disposeSocket() {
    _socketService.removeAllListeners();
    _socketService.disconnect();
    _socketInitialized = false; // ✅ IMPORTANT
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
//   Future<void> fetchCurrentBid({
//     required String auctionId,
//     String? productId,
//     String? lotId
//   })
//   async {
//     _setLoading(true);
//     errorMessage = null;
//     try {
//       String url = "${ApiConstants.currentBid}?auctionId=$auctionId";
//       if (productId != null) {
//         url += "&productId=$productId";
//       }
//       if (lotId != null) {
//         url += "&lotId=$lotId";
//       }
//       final jsonData = await callGetApi(url);
//       if (jsonData == null) {
//         errorMessage = "No response";
//       }
//       else if (jsonData['code'] == 200) {
//         final model = CurrentBidResponse.fromJson(jsonData);
//         currentBid = model.data?.currentBid ?? 0;
//       } else {
//     errorMessage = jsonData['message']?.toString() ?? "Something went wrong";
//       }
//     }
//     catch (e) {
//       errorMessage = e.toString();
//     }
//     _setLoading(false);
//   }
//
//   void listenToSocket({
//     required String auctionId,
//     required String productId,
//     String? lotId,
//   }) {
//     final socket = SocketService();
//
//     // ✅ JOIN ROOM
//     socket.joinBidRoom(
//       auctionId: auctionId,
//       productId: productId,
//       lotId: lotId,
//     );
//
//     // ✅ NEW BID LISTENER
//     socket.onNewBid((data) {
//       print("💰 Socket New Bid: $data");
//
//       final newAmount = data['data'];
//
//       if (newAmount != null) {
//         currentBid = int.tryParse(newAmount.toString()) ?? currentBid;
//         notifyListeners(); // 🔥 UI UPDATE
//       }
//     });
//
//     // ✅ REFRESH LISTENER (fallback API)
//     socket.onRefresh((_) {
//       print("🔄 Refresh event → calling API again");
//
//       fetchCurrentBid(
//         auctionId: auctionId,
//         productId: productId,
//         lotId: lotId,
//       );
//     });
//   }
//
//   // ✅ CLEANUP
//   void disposeSocket() {
//     SocketService().removeAllListeners();
//   }
//
//   void clearBid() {
//     currentBid = 0;
//     errorMessage = null;
//     notifyListeners();
//   }
// }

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