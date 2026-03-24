import 'package:socket_io_client/socket_io_client.dart' as IO;

class SocketService {
  static final SocketService _instance = SocketService._internal();
  factory SocketService() => _instance;

  SocketService._internal();

  IO.Socket? socket;

  bool get isConnected => socket?.connected ?? false;

  /// CONNECT
  void connect() {
    if (socket != null && socket!.connected) {
      print("⚠️ Socket already connected");
      return;
    }

    socket = IO.io(
      // "http://192.168.1.28:5000",
       "https://vsb.youdoyou.cloud",
      IO.OptionBuilder()
          .setTransports(['websocket'])
          .disableAutoConnect()
          .build(),
    );

    socket!.connect();

    socket!.onConnect((_) {
      print("✅ Socket Connected");
    });

    socket!.onDisconnect((_) {
      print("❌ Socket Disconnected");
    });

    socket!.onConnectError((err) {
      print("❌ Connect Error: $err");
    });

    socket!.onError((err) {
      print("❌ Socket Error: $err");
    });

    socket!.onReconnect((_) {
      print("🔄 Socket Reconnected");
    });

    socket!.onReconnectAttempt((_) {
      print("🔄 Reconnect Attempt...");
    });
  }

  /// WAIT FOR CONNECTION
  Future<void> waitForConnection() async {
    int retry = 0;

    while (!(socket?.connected ?? false)) {
      await Future.delayed(const Duration(milliseconds: 100));
      retry++;

      if (retry > 30) {
        print("❌ Socket connection timeout");
        break;
      }
    }
  }

  /// DISCONNECT
  void disconnect() {
    socket?.dispose();
    socket = null;
  }

  // =========================================================
  // 🔥 NEW: JOIN BID ROOM
  // =========================================================
  Future<void> joinBidRoom({
    required String auctionId,
    String? productId,
    String? lotId,
  }) async {
    await waitForConnection();

    if (!isConnected) return;

    final data = {
      "auctionId": auctionId,
      if (productId != null) "productId": productId,
      if (lotId != null) "lotId": lotId,
    };

    socket!.emit("joinBidRoom", data);

    print("📡 Joining Bid Room: $data");
  }

  /// LISTEN: JOINED CONFIRMATION
  void onJoinedBidRoom(Function(dynamic) callback) {
    socket?.off("joinedBidRoom");
    socket?.on("joinedBidRoom", callback);
  }

  // =========================================================
  // 🔥 NEW: LISTEN NEW BID
  // =========================================================
  void onNewBid(Function(dynamic) callback) {
    socket?.off("newBid");
    socket?.on("newBid", callback);
  }

  // =========================================================
  // 🔥 NEW: REFRESH EVENT
  // =========================================================
  void onRefresh(Function(dynamic) callback) {
    socket?.off("refresh");
    socket?.on("refresh", callback);
  }

  /// REMOVE ALL LISTENERS (OPTIONAL CLEANUP)
  void removeAllListeners() {
    socket?.off("newBid");
    socket?.off("refresh");
    socket?.off("joinedBidRoom");
  }

  // =========================================================
  // 🔥 PLACE BID (UNCHANGED)
  // =========================================================
  Future<void> placeBid({
    required String productId,
    required double amount,
  }) async {
    await waitForConnection();

    if (!isConnected) return;

    socket!.emit("placeBid", {
      "productId": productId,
      "amount": amount,
    });
  }
}


// class SocketService {
//   static final SocketService _instance = SocketService._internal();
//   factory SocketService() => _instance;
//
//   SocketService._internal();
//
//   IO.Socket? socket;
//
//   bool get isConnected => socket?.connected ?? false;
//
//   ///  CONNECT (SAFE + STABLE)
//   void connect() {
//     if (socket != null && socket!.connected) {
//       print("⚠️ Socket already connected");
//       return;
//     }
//
//     socket = IO.io(
//       "https://vsb.youdoyou.cloud",
//       // "http://192.168.1.28:5000",
//       IO.OptionBuilder()
//           .setTransports(['websocket'])
//           .disableAutoConnect()
//           .build(),
//     );
//
//     socket!.connect(); // manual connect
//
//     ///  CONNECTION EVENTS
//     socket!.onConnect((_) {
//       print("✅ Socket Connected");
//     });
//
//     socket!.onDisconnect((_) {
//       print("❌ Socket Disconnected");
//     });
//
//     socket!.onConnectError((err) {
//       print("❌ Connect Error: $err");
//     });
//
//     socket!.onError((err) {
//       print("❌ Socket Error: $err");
//     });
//
//     ///  RECONNECT EVENTS
//     socket!.onReconnect((_) {
//       print("🔄 Socket Reconnected");
//     });
//
//     socket!.onReconnectAttempt((_) {
//       print("🔄 Reconnect Attempt...");
//     });
//   }
//
//   ///  WAIT FOR CONNECTION (VERY IMPORTANT)
//   Future<void> waitForConnection() async {
//     int retry = 0;
//
//     while (!(socket?.connected ?? false)) {
//       await Future.delayed(const Duration(milliseconds: 100));
//       retry++;
//
//       if (retry > 30) {
//         print("❌ Socket connection timeout");
//         break;
//       }
//     }
//   }
//
//   /// DISCONNECT
//   void disconnect() {
//     socket?.dispose();
//     socket = null;
//   }
//
//   /// JOIN auction room (SAFE)
//   Future<void> joinAuction(String productId) async {
//     await waitForConnection();
//
//     if (!isConnected) return;
//
//     socket!.emit("joinAuction", productId);
//     print("📡 Joined auction: $productId");
//   }
//
//   /// LEAVE auction room
//   void leaveAuction(String productId) {
//     if (!isConnected) return;
//
//     socket!.emit("leaveAuction", productId);
//   }
//
//   ///  PLACE BID
//   Future<void> placeBid({
//     required String productId,
//     required double amount,
//   }) async {
//     await waitForConnection();
//
//     if (!isConnected) return;
//
//     socket!.emit("placeBid", {
//       "productId": productId,
//       "amount": amount,
//     });
//   }
//
//   ///  LISTEN BID UPDATES (SAFE - NO DUPLICATES)
//   void onBidUpdate(Function(dynamic) callback) {
//     socket?.off("bidUpdate"); // ✅ prevent duplicate listeners
//     socket?.on("bidUpdate", callback);
//   }
//
//   ///  REMOVE LISTENER
//   void removeBidUpdateListener() {
//     socket?.off("bidUpdate");
//   }
//
//   ///  GET CURRENT BID (ACK BASED - SAFE)
//   Future<void> getCurrentBid({
//     required String auctionId,
//     String? productId,
//     String? lotId,
//     required Function(dynamic) onSuccess,
//   }) async {
//     await waitForConnection();
//
//     if (!isConnected) {
//       print("❌ Socket not connected");
//       return;
//     }
//
//
//     final data = {
//       "auctionId": auctionId,
//       if (productId != null) "productId": productId,
//       if (lotId != null) "lotId": lotId,
//     };
//
//     print("📡 Sending getCurrentBid: $data");
//
//     socket!.emitWithAck(
//       "getCurrentBid",
//       data,
//       ack: (response) {
//         print("📡 Current Bid Response: $response");
//         onSuccess(response);
//       },
//     );
//   }
// }