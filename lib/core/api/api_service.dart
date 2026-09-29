import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../common/toaster.dart';

class ApiClient {
  static final ApiClient _instance = ApiClient._internal();

  factory ApiClient() {
    return _instance;
  }

  ApiClient._internal();

  final http.Client _client = http.Client();

  Future<Map<String, String>> _getHeaders({bool withToken = true}) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var token = prefs.getString("token");
    log('token: ${token}');
    return {
      'Content-Type': 'application/json',
      if (withToken && token != null) 'Authorization': token,
    };
  }


  Future<dynamic> get(String endpoint) async {
    try {
      final headers = await _getHeaders();

      final response = await _client.get(
        Uri.parse(endpoint),
        headers: headers,
      );

      log('GET $endpoint');
      log('Response: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        throw Exception("GET failed: ${response.statusCode}");
      }
    } catch (e) {
      log("GET Exception: $e");
      rethrow;
    }
  }

  Future<dynamic> post(
      String endpoint,
      Map<String, dynamic> body,
      ) async
  {
    try {
      final headers = await _getHeaders();

      final response = await _client.post(
        Uri.parse(endpoint),
        headers: headers,
        body: jsonEncode(body),
      );

      log('POST $endpoint');
      log('Body: $body');
      log('Response: ${response.body}');

      return jsonDecode(response.body);
    } catch (e) {
      log("POST Exception: $e");
      rethrow;
    }
  }

  Future<Map<String, dynamic>> postJson(
      String endpoint,
      Map<String, dynamic> body, {
        bool shouldEncode = true,
        bool withToken = true,
      }) async
  {
    try {
      final headers = await _getHeaders(withToken: withToken);

      final response = await _client.post(
        Uri.parse(endpoint),
        headers: headers,
        body: shouldEncode ? jsonEncode(body) : body,
      );

      log('POST JSON $endpoint');
      log('Body: $body');
      log('Status: ${response.statusCode}');
      log('Response: ${response.body}');

      final jsonData = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonData;
      } else {
        throw Exception(jsonData['message'] ?? "Something went wrong");
      }
    } catch (e) {
      log("POST JSON Exception: $e");
      rethrow;
    }
  }

  Future<void> callJsonPostApi(String endpoint,
      BuildContext context,
      Map<String, dynamic> body, {
        required void Function(Map<String, dynamic>) onSuccess,
        bool shouldSendToken = true,
      }) async
  {
    // final connectivityResults = await Connectivity().checkConnectivity();
    //
    // if (connectivityResults.contains(ConnectivityResult.none)) {
    //   if (context.mounted) {
    //     showSnackBar(
    //       'No internet connection. Please check your network.',
    //       context,
    //       isError: true,
    //     );
    //   }
    //   return;
    // }

    SharedPreferences prefs = await SharedPreferences.getInstance();
    var authToken = prefs.getString("token");

    try {
      final response = await http.post(
        Uri.parse(endpoint),
        headers: {
          "Content-Type": "application/json",
          if (shouldSendToken && authToken != null)
            "Authorization": authToken,
        },
        body: jsonEncode(body), // 🔥 IMPORTANT
      );

      final jsonData = jsonDecode(response.body);
      // final jsonData = safeJsonDecode(response.body);
      //
      // if (jsonData == null) {
      //   if (kDebugMode) {
      //     print("⚠️ Server did not return JSON");
      //   }
      //   return;
      // }

      if (kDebugMode) {
        log("REQUEST BODY: ${jsonEncode(body)}");
        log("RESPONSE: $jsonData");
        log("STATUS: ${response.statusCode}");
      }

      onSuccess(jsonData);
    } catch (e) {
      if (context.mounted) {
        showSnackBar('Server error..try again', context, isError: true);
      }

      if (kDebugMode) {
        log('Exception: $e');
      }
    }
  }

}

// Future<void> callPostApi(
//     String endpoint,
//     BuildContext context,
//     Map<String, String> body, {
//       required void Function(Map<String, dynamic>) onSuccess,
//       bool shouldSendToken = true,
//       Map<String, File>? filesWithKeys,
//     }) async
// {
//   final List<ConnectivityResult> connectivityResults = await Connectivity().checkConnectivity();
//
//   if (connectivityResults.contains(ConnectivityResult.none)) {
//     if (context.mounted) {
//       showSnackBar('No internet connection. Please check your network.', context);
//     }
//     return;
//   }
//   SharedPreferences prefs = await SharedPreferences.getInstance();
//   var authToken = prefs.getString("token");
//   log('auth token is $authToken');
//   log('endpoint is $endpoint');
//   if (kDebugMode) {
//     print('body is $body');
//     print('files is $filesWithKeys');
//   }
//   try {
//     final request = http.MultipartRequest('POST', Uri.parse(endpoint));
//     if (shouldSendToken) {
//       request.headers['Authorization'] = '$authToken';
//     }
//     request.fields.addAll(body);
//     if (filesWithKeys != null) {
//       for (var entry in filesWithKeys.entries) {
//         String key = entry.key;
//         File file = entry.value;
//         request.files.add(await http.MultipartFile.fromPath(key, file.path));
//       }
//     }
//     final response = await request.send();
//     final responseBody = await response.stream.bytesToString();
//     final jsonData = jsonDecode(responseBody);
//     if (kDebugMode) {
//       log('this is the api response  $jsonData');
//     }
//     if (kDebugMode) {
//       log('this is the api status code  ${response.statusCode}');
//     }
//     if (response.statusCode == 200 || response.statusCode == 201) {
//       onSuccess(jsonData);
//     } else if (response.statusCode == 400) {
//       if (context.mounted) {
//         showSnackBar('Server load issue found', context,isError: true);
//       }
//     } else {
//       if (context.mounted) {
//         showSnackBar('Something went wrong', context);
//       }
//     }
//   } on Exception catch (e) {
//     if (context.mounted) {
//       showSnackBar('Server error..try again', context);
//     }
//     if (kDebugMode) {
//       print('Exception: $e');
//     }
//   }
// }


  // Future<void> callPostJsonApi(String endpoint,
  //     BuildContext context,
  //     Map<String, dynamic> body, {
  //       bool shouldEncode = true,
  //       bool shouldSendToken = true,
  //       required void Function(Map<String, dynamic>) onSuccess,
  //       void Function(String message)? onError,
  //     }) async
  // {
  //   final connectivityResults = await Connectivity().checkConnectivity();
  //
  //   if (connectivityResults.contains(ConnectivityResult.none)) {
  //     if (context.mounted) {
  //       showSnackBar(
  //           'No internet connection. Please check your network.', context);
  //     }
  //     return;
  //   }
  //
  //   SharedPreferences prefs = await SharedPreferences.getInstance();
  //   var authToken = prefs.getString("token");
  //
  //   final headers = {
  //     'Content-Type': 'application/json',
  //     if (shouldSendToken && authToken != null) 'Authorization': authToken,
  //   };
  //
  //   try {
  //     final response = await http.post(
  //       Uri.parse(endpoint),
  //       body: shouldEncode ? jsonEncode(body) : body,
  //       headers: headers,
  //     );
  //
  //     final jsonResponse = jsonDecode(response.body);
  //
  //     // final jsonData = safeJsonDecode(response.body);
  //     //
  //     // if (jsonData == null) {
  //     //   if (kDebugMode) {
  //     //     print("⚠️ Server did not return JSON");
  //     //   }
  //     //   return;
  //     // }
  //
  //     if (kDebugMode) {
  //       print("STATUS CODE: ${response.statusCode}");
  //       print("RESPONSE: $jsonResponse");
  //     }
  //
  //     if (response.statusCode == 200 || response.statusCode == 201) {
  //       onSuccess(jsonResponse);
  //     } else {
  //       String message = jsonResponse['message'] ?? "Something went wrong";
  //
  //       if (onError != null) {
  //         onError(message);
  //       } else {
  //         if (context.mounted) {
  //           showSnackBar(message, context);
  //         }
  //       }
  //     }
  //   } catch (e) {
  //     if (context.mounted) {
  //       // showSnackBar('Server error.. try again', context);
  //     }
  //
  //     if (kDebugMode) {
  //       print("Exception: $e");
  //     }
  //   }
  // }

  Future<void> callPutApi(String endpoint,
      BuildContext context,
      Map<String, dynamic> body, {
        bool shouldEncode = true,
        required void Function(Map<String, dynamic>) onSuccess,
        void Function()? onBadRequest,
      }) async
  {
    // final List<ConnectivityResult> connectivityResults =
    // await Connectivity().checkConnectivity();
    //
    // if (connectivityResults.contains(ConnectivityResult.none)) {
    //   if (context.mounted) {
    //     showSnackBar(
    //         'No internet connection. Please check your network.', context);
    //   }
    //   return;
    // }
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var authToken = prefs.getString("token");

    final headers = {
      'Content-Type': 'application/json',
      if (authToken != null) 'Authorization': authToken,
    };

    log('PUT endpoint: $endpoint');
    if (kDebugMode) {
      print('PUT body: $body');
      print('PUT headers: $headers');
    }

    try {
      http.Response response = await http.put(
        Uri.parse(endpoint),
        headers: headers,
        body: shouldEncode ? jsonEncode(body) : body,
      );

      if (kDebugMode) {
        print('PUT response status: ${response.statusCode}');
        print('PUT response body: ${response.body}');
      }

      if (response.statusCode == 200 || response.statusCode == 201) {
        final jsonResponse = jsonDecode(response.body);
        onSuccess(jsonResponse);
      } else if (response.statusCode == 400) {
        if (onBadRequest != null) {
          onBadRequest();
        }
      } else {
        if (context.mounted) {
          showSnackBar('Something went wrong', context);
        }
      }
    } on Exception catch (e) {
      if (context.mounted) {
        showSnackBar('Server error..try again', context);
      }
      if (kDebugMode) {
        print('Exception: $e');
      }
    }
  }

  Future<void> callMultiplePostApi(String endpoint,
      BuildContext context,
      Map<String, String> body, {
        required void Function(Map<String, dynamic>) onSuccess,
        Map<String, List<File>>? filesWithKeys,
      }) async
  {
    // final List<ConnectivityResult> connectivityResults =
    // await Connectivity().checkConnectivity();
    //
    // if (connectivityResults.contains(ConnectivityResult.none)) {
    //   if (context.mounted) {
    //     showSnackBar(
    //         'No internet connection. Please check your network.', context);
    //   }
    //   return;
    // }

    SharedPreferences prefs = await SharedPreferences.getInstance();
    var authToken = prefs.getString("token");

    log('auth token is $authToken');
    log('endpoint is $endpoint');

    if (kDebugMode) {
      print('body is $body');
      print('files is $filesWithKeys');
    }

    try {
      final request = http.MultipartRequest('POST', Uri.parse(endpoint));

      request.headers['Authorization'] = '$authToken';
      request.fields.addAll(body);

      if (filesWithKeys != null) {
        for (var entry in filesWithKeys.entries) {
          String key = entry.key;
          List<File> files = entry.value;

          for (var file in files) {
            request.files.add(
              await http.MultipartFile.fromPath(key, file.path),
            );
          }
        }
      }

      final response = await request.send();
      final responseBody = await response.stream.bytesToString();

      Map<String, dynamic>? jsonData;

      try {
        jsonData = jsonDecode(responseBody);
      } catch (_) {
        jsonData = null;
      }

      if (kDebugMode) {
        print('API STATUS CODE: ${response.statusCode}');
        print('API RESPONSE: $responseBody');
      }

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (jsonData != null) {
          onSuccess(jsonData);
        }
      }

      else if (response.statusCode == 400) {
        if (context.mounted) {
          showSnackBar(
            jsonData?["message"] ?? "Bad request. Please check your data.",
            context,
          );
        }
      }

      else if (response.statusCode == 401) {
        if (context.mounted) {
          showSnackBar("Unauthorized. Please login again.", context);
        }
      }
      else {
        if (context.mounted) {
          showSnackBar(
            jsonData?["message"] ?? "Unexpected error occurred",
            context,
          );
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('Exception: $e');
      }

      if (context.mounted) {
        showSnackBar('Server error..try again', context);
      }
    }
  }

  Future<void> callPatchApi(String endpoint,
      BuildContext context,
      Map<String, dynamic> body, {
        Map<String, File>? filesWithKeys,
        required void Function(Map<String, dynamic>) onSuccess,
      }) async
  {
    final prefs = await SharedPreferences.getInstance();
    final authToken = prefs.getString("token");

    if (authToken == null) {
      showSnackBar("Session expired. Please login again.", context);
      return;
    }

    try {
      final request = http.MultipartRequest(
        'PATCH',
        Uri.parse(endpoint),
      );

      request.headers.addAll({
        "Authorization": authToken,
        "Accept": "application/json",
      });

      request.fields.addAll(
        body.map((key, value) => MapEntry(key, value.toString())),
      );

      if (filesWithKeys != null) {
        for (final entry in filesWithKeys.entries) {
          request.files.add(
            await http.MultipartFile.fromPath(
              entry.key,
              entry.value.path,
            ),
          );
        }
      }

      final response = await request.send();
      final responseBody = await response.stream.bytesToString();

      debugPrint("PATCH STATUS: ${response.statusCode}");
      debugPrint("PATCH RESPONSE: $responseBody");

      final decoded = jsonDecode(responseBody);

      if (response.statusCode == 200 || response.statusCode == 201) {
        onSuccess(decoded);
      } else {
        showSnackBar(decoded['message'] ?? "Unauthorized", context);
      }
    } catch (e) {
      showSnackBar("Server error. Try again.", context);
      debugPrint("PATCH Exception: $e");
    }
  }

  Future<dynamic> callDeleteApi(String url,
      BuildContext context,
      Map<String, String> body, {
        bool shouldSendToken = true,
      }) async
  {
    // final connectivityResults = await Connectivity().checkConnectivity();
    //
    // if (connectivityResults.contains(ConnectivityResult.none)) {
    //   if (context.mounted) {
    //     showSnackBar(
    //       'No internet connection. Please check your network.',
    //       context,
    //       isError: true,
    //     );
    //   }
    //   return null;
    // }

    SharedPreferences prefs = await SharedPreferences.getInstance();
    var authToken = prefs.getString("token");

    try {
      final response = await http.delete(
        Uri.parse(url),
        headers: {
          "Content-Type": "application/json",
          if (shouldSendToken && authToken != null)
            "Authorization": authToken,
        },
        body: jsonEncode(body),
      );

      final jsonData = jsonDecode(response.body);

      if (kDebugMode) {
        log("DELETE BODY: ${jsonEncode(body)}");
        log("RESPONSE: $jsonData");
        log("STATUS: ${response.statusCode}");
      }

      if (response.statusCode == 200) {
        return jsonData;
      } else {
        if (context.mounted) {
          showSnackBar(
            jsonData['message'] ?? 'Something went wrong',
            context,
            isError: true,
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        showSnackBar('Server error..try again', context, isError: true);
      }

      if (kDebugMode) {
        log('Exception: $e');
      }
    }

    return null;
  }

  dynamic safeJsonDecode(String responseBody) {
    try {
      return jsonDecode(responseBody);
    } catch (e) {
      if (kDebugMode) {
        print("❌ Not JSON response:");
        print(responseBody);
      }
      return null;
    }
  }
