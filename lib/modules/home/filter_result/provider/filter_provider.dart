import 'package:flutter/material.dart';

import '../../../../core/api/api_service.dart';
import '../../../../core/constant/api_url.dart';
import '../model/filter_model.dart';

class FilterProvider extends ChangeNotifier {

  bool isLoading = false;
  String? error;

  List<FilterProduct> products = [];

  void _setLoading(bool value) {
    isLoading = value;
    notifyListeners();
  }

  Future<void> fetchFilteredProducts({
    required BuildContext context,
    required Map<String, dynamic> filters,
    bool isLiveAuction = false, // 👈 NEW
  }) async {
    _setLoading(true);
    error = null;

    try {
      debugPrint("Filter Body -> $filters");

      /// ✅ CHANGE API BASED ON FLAG
      final url = isLiveAuction
          ? ApiConstants.auctionFilter
          : ApiConstants.filter;

      final jsonData = await ApiClient().post(url, filters);

      if (jsonData["code"] == 200) {
        final response = FilterProductResponse.fromJson(jsonData);
        products = response.data;
      } else {
        error = jsonData["message"];
      }
    } catch (e) {
      error = e.toString();
    } finally {
      _setLoading(false);
    }
  }



  // Future<void> fetchFilteredProducts({
  //   required BuildContext context,
  //   required Map<String, dynamic> filters,
  // }) async
  // {
  //   _setLoading(true);
  //   error = null;
  //
  //   try {
  //     debugPrint("Filter Body -> $filters");
  //     await callJsonPostApi(
  //       ApiConstants.filter,
  //       context,
  //       filters,
  //       onSuccess: (jsonData) {
  //         if (jsonData["code"] == 200) {
  //           final response = FilterProductResponse.fromJson(jsonData);
  //           products = response.data;
  //         } else {
  //           error = jsonData["message"];
  //         }
  //
  //         _setLoading(false);
  //       },
  //     );
  //
  //   } catch (e) {
  //
  //     error = e.toString();
  //     _setLoading(false);
  //
  //   }
  // }
}