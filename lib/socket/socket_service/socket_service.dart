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
      print(" Socket already connected");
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
      print("Socket Connected");
    });

    socket!.onDisconnect((_) {
      print("Socket Disconnected");
    });

    socket!.onConnectError((err) {
      print("Connect Error: $err");
    });

    socket!.onError((err) {
      print(" Socket Error: $err");
    });

    socket!.onReconnect((_) {
      print("Socket Reconnected");
    });

    socket!.onReconnectAttempt((_) {
      print("Reconnect Attempt...");
    });
  }

  Future<void> waitForConnection() async {
    int retry = 0;

    while (!(socket?.connected ?? false)) {
      await Future.delayed(const Duration(milliseconds: 100));
      retry++;

      if (retry > 30) {
        print("Socket connection timeout");
        break;
      }
    }
  }


  void disconnect() {
    socket?.dispose();
    socket = null;
  }


  // JOIN BID ROOM
  Future<void> joinBidRoom({
    required String auctionId,
    String? productId,
    String? lotId,
  }) async {
    await waitForConnection();

    if (!isConnected) return;

    final data = {"auctionId": auctionId,
      if (productId != null) "productId": productId,
      if (lotId != null) "lotId": lotId,
    };

    socket!.emit("joinBidRoom", data);

    print("📡 Joining Bid Room: $data");
  }

  void onJoinedBidRoom(Function(dynamic) callback) {
    socket?.off("joinedBidRoom");
    socket?.on("joinedBidRoom", callback);
  }


  // LISTEN NEW BID
  void onNewBid(Function(dynamic) callback) {
    socket?.off("newBid");
    socket?.on("newBid", callback);
  }

  // REFRESH EVENT
  void onRefresh(Function(dynamic) callback) {
    socket?.off("refresh");
    socket?.on("refresh", callback);
  }

  void removeAllListeners() {
    socket?.off("newBid");
    socket?.off("refresh");
    socket?.off("joinedBidRoom");
  }

  //  PLACE BID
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
