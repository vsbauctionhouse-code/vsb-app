import 'package:flutter/material.dart';

import '../../../../core/api/api_service.dart';
import '../../../../core/constant/api_url.dart';
import '../model/notification_model.dart';


class NotificationProvider extends ChangeNotifier {
  NotificationResponse _notificationResponse =
  NotificationResponse(code: 0, message: '', data: []);

  NotificationResponse get notificationResponse => _notificationResponse;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  // 🔥 PAGINATION STATES
  int _page = 1;
  final int _limit = 10;

  bool _hasMore = true;
  bool _isFetchingMore = false;

  List<AppNotification> _notifications = [];

  List<AppNotification> get notifications => _notifications;
  bool get hasMore => _hasMore;
  bool get isFetchingMore => _isFetchingMore;

  /// 🔥 Fetch Notifications (Pagination Supported)
  Future<void> fetchNotifications({bool isLoadMore = false}) async {
    if (isLoadMore) {
      if (_isFetchingMore || !_hasMore) return;
      _isFetchingMore = true;
    } else {
      _isLoading = true;
      _errorMessage = null;
      _page = 1;
      _hasMore = true;
      _notifications.clear();
    }

    notifyListeners();

    try {
      final url =
          "${ApiConstants.userNotifications}?page=$_page&limit=$_limit";

      final jsonData = await ApiClient().get(url);
      // final jsonData = await callGetApi(url);

      if (jsonData != null) {
        final response = NotificationResponse.fromJson(jsonData);

        final newData = response.data ?? [];

        if (isLoadMore) {
          _notifications.addAll(newData);
        } else {
          _notifications = newData;
        }

        /// 🔥 CHECK END
        if (newData.length < _limit) {
          _hasMore = false;
        } else {
          _page++;
        }

        _notificationResponse = response;
      } else {
        _errorMessage = "Something went wrong";
      }
    } catch (e) {
      _errorMessage = e.toString();
    }

    _isLoading = false;
    _isFetchingMore = false;
    notifyListeners();
  }
}

// class NotificationProvider extends ChangeNotifier {
//   NotificationResponse _notificationResponse =
//   NotificationResponse(code: 0, message: '', data: []);
//
//   NotificationResponse get notificationResponse => _notificationResponse;
//
//   bool _isLoading = false;
//   bool get isLoading => _isLoading;
//
//   String? _errorMessage;
//   String? get errorMessage => _errorMessage;
//
//   /// 🔥 Fetch Notifications
//   Future<void> fetchNotifications() async {
//     _isLoading = true;
//     _errorMessage = null;
//     notifyListeners();
//
//     try {
//       final jsonData =
//       await callGetApi(ApiConstants.userNotifications);
//
//       if (jsonData != null) {
//         _notificationResponse = NotificationResponse.fromJson(jsonData);
//       } else {
//         _errorMessage = "Something went wrong";
//       }
//     } catch (e) {
//       _errorMessage = e.toString();
//     }
//
//     _isLoading = false;
//     notifyListeners();
//   }
// }