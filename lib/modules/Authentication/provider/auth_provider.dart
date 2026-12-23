import 'dart:io';
import 'package:Galleria/core/services/navigation_service.dart';
import 'package:Galleria/modules/dashboard/views/dashboard_tab_screen.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import '../../../core/api/api_service.dart';
import '../../../core/common/toaster.dart';
import '../../../core/constant/api_url.dart';
import '../../../core/services/storage_service.dart';
import '../screens/otp/otp_screen.dart';

class AuthProvider extends ChangeNotifier {
  final _storageService = StorageService.instance;

  bool signupLoader = false;
  bool loginLoader = false;
  bool otpLoader = false;

  // String _fcmToken = "";
  // String get fcmToken => _fcmToken;
  //
  // set fcmToken(value) {
  //   _fcmToken = value;
  //   notifyListeners();
  // }

  String _fcmToken = "";

  String get fcmToken {
    if (_fcmToken.isEmpty) {
      return _storageService.getString(StorageKeys.fcmToken) ?? "";
    }
    return _fcmToken;
  }

  set fcmToken(String value) {
    _fcmToken = value;
    if (value.isNotEmpty) {
      _storageService.setString(StorageKeys.fcmToken, value);
    }
    notifyListeners();
  }

  AuthProvider() {
    _initializeFcmToken();
    _listenToTokenRefresh();
  }

  void _listenToTokenRefresh() {
    FirebaseMessaging.instance.onTokenRefresh.listen((token) {
      if (token.isNotEmpty) {
        _fcmToken = token;
        _storageService.setString(StorageKeys.fcmToken, token);
        debugPrint("FCM Token Refreshed: $_fcmToken");
        notifyListeners();
      }
    });
  }

  Future<void> _initializeFcmToken() async {
    try {
      if (Platform.isIOS) {
        final apnsToken = await FirebaseMessaging.instance.getAPNSToken();
        if (apnsToken == null) {
          debugPrint(
              "APNS token not available yet, postponing FCM token fetch.");
          return;
        }
      }

      final token = await FirebaseMessaging.instance.getToken();

      if (token != null && token.isNotEmpty) {
        _fcmToken = token;
        _storageService.setString(StorageKeys.fcmToken, token);

        debugPrint("FCM Token: $_fcmToken");

        notifyListeners();
      }
    } catch (e) {
      debugPrint("FCM Token Error: $e");
    }
  }

  bool _isLoginLoading = false;
  bool get isLoginLoading => _isLoginLoading;

  set isLoginLoading(bool value) {
    _isLoginLoading = value;
    notifyListeners();
  }

  bool _isSignUpLoading = false;
  bool get isSignUpLoading => _isSignUpLoading;

  set isSignUpLoading(bool value) {
    _isSignUpLoading = value;
    notifyListeners();
  }

  bool _isOtpLoading = false;
  bool get isOtpLoading => _isOtpLoading;

  set isOtpLoading(bool value) {
    _isOtpLoading = value;
    notifyListeners();
  }

  Future<void> signupApi(String email, String fullName) async {
    print("Ayush Signup");
    isSignUpLoading = true;

    try {
      final res = await ApiClient().postJson(
        ApiConstants.signup,
        {
          "email": email,
          "fullName": fullName,
        },
      );

      if (res['code'] == 201) {
        _storageService.setBool(StorageKeys.isSignedUp, true);
        _storageService.remove(StorageKeys.isGuestUser);
        _storageService.setString(StorageKeys.userEmail, email);
        NavigationService.push(OtpScreen(email: email));
      } else {
        ToastUtil.showErrorToast(res['message'] ?? "Signup failed");
      }
    } catch (e) {
      ToastUtil.showErrorToast(e.toString());
    }

    isSignUpLoading = false;
  }

  Future<void> loginApi(String email) async {
    isLoginLoading = true;

    try {
      final res = await ApiClient().postJson(
        ApiConstants.login,
        {
          "email": email,
        },
      );

      if (res['code'] == 200 || res['code'] == 201) {
        _storageService.setBool(StorageKeys.isSignedUp, true);
        _storageService.remove(StorageKeys.isGuestUser);

        NavigationService.push(OtpScreen(email: email));
      } else {
        ToastUtil.showErrorToast(res['message'] ?? "Login failed");
      }
    } catch (e) {
      ToastUtil.showErrorToast(e.toString());
    }

    isLoginLoading = false;
  }

  Future<void> otpVerifyApi(String email, String otp) async {
    isOtpLoading = true;

    try {
      // if (_fcmToken.isEmpty) {
      //   final token = await FirebaseMessaging.instance.getToken();
      //
      //   if (token != null && token.isNotEmpty) {
      //     _fcmToken = token;
      //   }
      // }

      debugPrint("OTP Verify FCM Token: $_fcmToken");

      final res = await ApiClient().postJson(
        ApiConstants.otpVerify,
        {
          "email": email,
          "otp": otp,
          "fcmToken": _fcmToken,
        },
      );

      if (res['code'] == 200 || res['code'] == 201) {
        final token = res['data']?['token'];

        if (token == null || token.toString().isEmpty) {
          ToastUtil.showToast("Token not received from server");
        }

        _storageService.setString(StorageKeys.token, token);
        _storageService.setBool(StorageKeys.isOtpVerified, true);
        _storageService.remove(StorageKeys.userEmail);

        // try {
        //   String? fcmToken = await FirebaseMessaging.instance.getToken();
        //
        //   if (fcmToken != null) {
        //     await sendFcmTokenToServer(fcmToken);
        //   }
        // } catch (e) {
        //   debugPrint("FCM Error: $e");
        // }

        NavigationService.pushAndRemoveUntil(DashboardTabScreen());
      } else {
        ToastUtil.showErrorToast(res['message'] ?? "OTP verification failed");
      }
    } catch (e) {
      ToastUtil.showErrorToast(e.toString());
    }

    isOtpLoading = false;
  }

  // Future<void> sendFcmTokenToServer(String token) async {
  //   try {
  //     await ApiClient().postJson(
  //       ApiConstants.saveFcmToken,
  //       {
  //         "fcmToken": token,
  //       },
  //     );
  //
  //     debugPrint("FCM token saved");
  //   } catch (e) {
  //     debugPrint(" Failed to save FCM token: $e");
  //   }
  // }
}
