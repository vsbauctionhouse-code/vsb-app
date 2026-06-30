import 'dart:convert';
import 'dart:developer';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../services/storage_service.dart';
import '../services/navigation_service.dart';
import '../common/toaster.dart';

/// GET — returns (responseBody, statusCode)
Future<(dynamic, int)> callGetApi(String url) async {
  try {
    final token = await StorageService().getString(StorageKeys.token);
    final response = await http.get(
      Uri.parse(url),
      headers: {
        'Content-Type': 'application/json',
        if (token != null && token.isNotEmpty) 'Authorization': token,
      },
    );

    log('GET $url → ${response.statusCode}');

    final body = jsonDecode(response.body);

    if (response.statusCode == 401) {
      await StorageService().clear();
      // Navigate to login — handled by AppLauncher on next launch
    }

    return (body, response.statusCode);
  } catch (e) {
    developerPrint(e);
    return (null, 0);
  }
}

/// POST / PUT / DELETE — JSON body
Future<void> sendJson({
  String method = 'POST',
  required String url,
  required Map<String, dynamic> body,
  required void Function(Map<String, dynamic> json, int statusCode) onSuccess,
  void Function(Map<String, dynamic> json)? onBadRequest,
  bool shouldEncode = true,
}) async {
  final connectivityResults = await Connectivity().checkConnectivity();
  if (connectivityResults.contains(ConnectivityResult.none)) {
    final ctx = NavigationService.context;
    if (ctx != null && ctx.mounted) {
      showSnackBar('No internet connection. Please check your network.', ctx, isError: true);
    }
    return;
  }

  try {
    final token = await StorageService().getString(StorageKeys.token);

    final request = http.Request(method, Uri.parse(url))
      ..headers.addAll({
        'Content-Type': 'application/json',
        if (token != null && token.isNotEmpty) 'Authorization': token,
      })
      ..body = shouldEncode ? jsonEncode(body) : body.toString();

    final streamed = await request.send();
    final responseBody = await streamed.stream.bytesToString();

    log('$method $url → ${streamed.statusCode}');
    log('Body: $body');
    log('Response: $responseBody');
    developerPrint('token    $token');

    final jsonData = jsonDecode(responseBody) as Map<String, dynamic>;

    if (streamed.statusCode == 401) {
      await StorageService().clear();
      return;
    }

    if ([200, 201, 202, 204].contains(streamed.statusCode)) {
      onSuccess(jsonData, streamed.statusCode);
    } else if (streamed.statusCode == 400) {
      final ctx = NavigationService.context;
      if (ctx != null && ctx.mounted) {
        showSnackBar(jsonData['message'] ?? 'Bad request', ctx, isError: true);
      }
      onBadRequest?.call(jsonData);
    } else {
      final ctx = NavigationService.context;
      if (ctx != null && ctx.mounted) {
        showSnackBar(jsonData['message'] ?? 'Something went wrong', ctx, isError: true);
      }
    }
  } catch (e) {
    developerPrint(e);
    final ctx = NavigationService.context;
    if (ctx != null && ctx.mounted) {
      showSnackBar('Server error. Try again.', ctx, isError: true);
    }
  }
}

/// Multipart file upload — http package
Future<void> sendMultipart({
  required String method,
  required String url,
  required Map<String, String> body,
  required void Function(Map<String, dynamic>, int code) onSuccess,
  Map<String, dynamic>? files,
}) async {
  try {
    final token = await StorageService().getString(StorageKeys.token);
    final request = http.MultipartRequest(method, Uri.parse(url));

    if (token != null && token.isNotEmpty) {
      request.headers['Authorization'] = token;
    }

    request.fields.addAll(body);

    if (files != null) {
      for (final entry in files.entries) {
        final value = entry.value;
        if (value is String) {
          request.files.add(await http.MultipartFile.fromPath(entry.key, value));
        } else if (value is List<String>) {
          for (final path in value) {
            request.files.add(await http.MultipartFile.fromPath(entry.key, path));
          }
        }
      }
    }

    final response = await request.send();
    final responseBody = await response.stream.bytesToString();

    log('$method (multipart) $url → ${response.statusCode}');

    final jsonData = jsonDecode(responseBody) as Map<String, dynamic>;

    if ([200, 201, 202].contains(response.statusCode)) {
      onSuccess(jsonData, response.statusCode);
    } else {
      final ctx = NavigationService.context;
      if (ctx != null && ctx.mounted) {
        showSnackBar(jsonData['message'] ?? 'Upload failed', ctx, isError: true);
      }
    }
  } catch (e) {
    developerPrint(e);
  }
}

/// DELETE with JSON body
Future<void> sendDelete({
  required String url,
  Map<String, dynamic> body = const {},
  required void Function(Map<String, dynamic> json, int statusCode) onSuccess,
  void Function(Map<String, dynamic> json)? onBadRequest,
}) async {
  await sendJson(
    method: 'DELETE',
    url: url,
    body: body,
    onSuccess: onSuccess,
    onBadRequest: onBadRequest,
  );
}

void developerPrint(dynamic e) {
  if (kDebugMode) {
    log('Exception: $e');
  }
}


