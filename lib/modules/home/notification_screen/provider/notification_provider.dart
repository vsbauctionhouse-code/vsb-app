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

  /// 🔥 Fetch Notifications
  Future<void> fetchNotifications() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final jsonData =
      await callGetApi(ApiConstants.userNotifications);

      if (jsonData != null) {
        _notificationResponse = NotificationResponse.fromJson(jsonData);
      } else {
        _errorMessage = "Something went wrong";
      }
    } catch (e) {
      _errorMessage = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }
}