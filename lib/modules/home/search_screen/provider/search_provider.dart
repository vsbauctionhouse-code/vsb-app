import 'package:flutter/material.dart';

import '../../../../core/api/api_service.dart';
import '../../../../core/constant/api_url.dart';
import '../model/search_model.dart';
import 'package:flutter/foundation.dart';

ProductListResponse parseProductListResponse(Map<String, dynamic> json) {
  return ProductListResponse.fromJson(json);
}
class ProductListProvider extends ChangeNotifier {
  List<ProductItem> products = [];
  List<ProductItem> productsAuctions = [];

  bool isLoading = false;
  String? error;

  int _requestId = 0;

  void _setLoading(bool value) {
    isLoading = value;
    notifyListeners();
  }
  Future<void> fetchProducts({String? search}) async {
    final currentRequestId = ++_requestId;

    _setLoading(true);
    error = null;

    try {
      final encodedSearch =
      search != null ? Uri.encodeQueryComponent(search) : "";

      final url = "${ApiConstants.productList}?searchData=$encodedSearch";

      final json = await ApiClient().get(url);

      if (currentRequestId != _requestId) return;

      if (json != null && json['code'] == 200) {
        final response = await compute(
          parseProductListResponse,
          Map<String, dynamic>.from(json),
        );

        products = List.from(response.data.buyNow);
        productsAuctions = List.from(response.data.auction);
      } else {
        error = json?["message"];
        products = [];
        productsAuctions = [];
      }
    } catch (e) {
      if (currentRequestId != _requestId) return;

      error = e.toString();
      products = [];
      productsAuctions = [];
    }

    if (currentRequestId == _requestId) {
      _setLoading(false);
    }
  }

  // Future<void> fetchProducts({String? search}) async {
  //   final currentRequestId = ++_requestId;
  //
  //   _setLoading(true);
  //   error = null;
  //
  //   try {
  //     final encodedSearch =
  //     search != null ? Uri.encodeQueryComponent(search) : "";
  //
  //     final url = "${ApiConstants.productList}?searchData=$encodedSearch";
  //
  //     final json = await ApiClient().get(url);
  //
  //     if (currentRequestId != _requestId) return;
  //
  //     if (json != null && json['code'] == 200) {
  //       final response = ProductListResponse.fromJson(json);
  //
  //       products = [...response.data.buyNow,
  //
  //       ]; productsAuctions = [...response.data.auction,
  //
  //       ];
  //     } else {
  //       error = json?["message"];
  //       products = [];
  //       productsAuctions = [];
  //     }
  //   } catch (e) {
  //     if (currentRequestId != _requestId) return;
  //     error = e.toString();
  //     productsAuctions = [];
  //     products = [];
  //   }
  //
  //   if (currentRequestId == _requestId) {
  //     _setLoading(false);
  //   }
  // }
}