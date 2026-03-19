import 'package:flutter/material.dart';

import '../socket_service/socket_service.dart';

class SocketProvider extends ChangeNotifier {
  final socketService = SocketService();

  void initSocket() {
    socketService.connect();

    socketService.socket?.on("newBid", (data) {
      print("🔥 New Bid: $data");
      notifyListeners();
    });
  }
}