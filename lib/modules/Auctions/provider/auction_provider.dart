import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart';
import '../../../core/api/api_service.dart';
import '../../../core/constant/api_url.dart';
import '../model/auction_model.dart';
import '../model/bid_history_model.dart';
import '../model/lot_details_model.dart';
import '../model/lot_model.dart';
import '../model/product_detail_model.dart';
import '../model/product_model.dart';

class AuctionProvider extends ChangeNotifier {
  bool isLoadingLive = true;
  bool isLoadingUpcoming = true;
  bool isLoadingPast = true;

  List<Auction> liveAuctions = [];
  List<Auction> upcomingAuctions = [];
  List<Auction> pastAuctions = [];


  bool isLoading = false;
  String? error;

  List<BidHistory> history = [];

  String? errorMessage;

  void _bidLoading(bool value) {
    isLoading = value;
    notifyListeners();
  }


  Future<void> fetchAuctions(String type) async {
    try {
      _setLoading(type, true);
      errorMessage = null;
      notifyListeners();

      final jsonData = await ApiClient().get(
      // final jsonData = await callGetApi(
        "${ApiConstants.auctionList}?auctionType=$type",
      );

      if (jsonData != null && jsonData['code'] == 200) {
        final response = AuctionListResponse.fromJson(jsonData);

        if (type == "live") liveAuctions = response.data;
        if (type == "upcoming") upcomingAuctions = response.data;
        if (type == "past") pastAuctions = response.data;
      } else {
        errorMessage = "Failed to load $type auctions";
      }
    } catch (e) {
      if (e.toString().contains('SocketException')) {
        errorMessage = "Unable to connect to server. Please check your internet.";
      } else {
        errorMessage = "Something went wrong. Please try again.";
      }

      debugPrint("BuyNow Error: $e");
    }

    _setLoading(type, false);
    notifyListeners();
  }

  void _setLoading(String type, bool value) {
    if (type == "live") isLoadingLive = value;
    if (type == "upcoming") isLoadingUpcoming = value;
    if (type == "past") isLoadingPast = value;
  }


  Map<String, bool> productLoading = {};
  Map<String, List<AuctionProduct>> auctionProducts = {};
  Map<String, String?> productErrors = {};
  Set<String> fetchedProductGroups = {};

  int _requestId = 0;

  Future<void> fetchProductsByAuction(String auctionId, {String? search}) async
  {
    final currentRequestId = ++_requestId;

    productLoading[auctionId] = true;
    productErrors[auctionId] = null;
    notifyListeners();

    try {
      final encodedSearch = search != null ? Uri.encodeQueryComponent(search) : "";

      final url =
          "${ApiConstants.productsByAuction}?_id=$auctionId"
          "${encodedSearch.isNotEmpty ? "&searchData=$encodedSearch" : ""}";

      final jsonData = await ApiClient().get(url);

      if (currentRequestId != _requestId) return;

      if (jsonData != null && jsonData['code'] == 200) {
        final response = AuctionProductsResponse.fromJson(jsonData);
        auctionProducts[auctionId] = response.data?.products ?? [];
      } else {
        productErrors[auctionId] = jsonData?['message'] ?? "Failed to load products";
        auctionProducts[auctionId] = [];
      }
    } catch (e) {
      if (currentRequestId != _requestId) return;

      String message = "Something went wrong";

      if (e.toString().contains("502")) {
        message = "Server is down. Please try again later";
      } else if (e.toString().contains("SocketException")) {
        message = "No internet connection";
      } else if (e.toString().contains("Timeout")) {
        message = "Request timed out";
      }

      productErrors[auctionId] = message;
      auctionProducts[auctionId] = [];
    }

    if (currentRequestId == _requestId) {
      productLoading[auctionId] = false;
      notifyListeners();
    }
  }

  Future<void> fetchProductsByIds(List<String> productIds) async {
    final groupKey = productIds.join(",");

    if (fetchedProductGroups.contains(groupKey)) return;

    fetchedProductGroups.add(groupKey);

    for (final productId in productIds) {
      if (productDetailsMap.containsKey(productId)) continue;

      await fetchProductDetails(productId);
    }
  }

  List<ProductDetails> getProductsByIds(List<String> productIds) {
    return productIds
        .map((id) => productDetailsMap[id])
        .whereType<ProductDetails>()
        .toList();
  }


  /// Shows a new bid in the auction's product list without loading it again.
  void updateCurrentBid(String auctionId, String productId, int bid) {
    final products = auctionProducts[auctionId];
    final index = products?.indexWhere((p) => p.id == productId) ?? -1;
    if (products == null || index == -1) return;

    final old = products[index];
    if (old.currentBid == bid) return;

    products[index] = AuctionProduct(
      id: old.id,
      productName: old.productName,
      productPhotos: old.productPhotos,
      estimatePrice: old.estimatePrice,
      currentBid: bid,
      isActive: old.isActive,
      isFavourite: old.isFavourite,
      isFollow: old.isFollow,
      reservePrice: old.reservePrice,
    );
    notifyListeners();
  }

  List<AuctionProduct> getProducts(String auctionId) => auctionProducts[auctionId] ?? [];

  bool isProductLoading(String auctionId) => productLoading[auctionId] ?? false;

  String? getProductError(String auctionId) => productErrors[auctionId];

  void clearProducts(String auctionId) {
    auctionProducts.remove(auctionId);
    productLoading.remove(auctionId);
    productErrors.remove(auctionId);
    notifyListeners();
  }


  List<AuctionLot> getLots(String auctionId) => auctionLots[auctionId] ?? [];

  bool isLotLoading(String auctionId) => lotLoading[auctionId] ?? false;

  String? getLotError(String auctionId) => lotErrors[auctionId];

  void clearLots(String auctionId) {
    auctionLots.remove(auctionId);
    lotLoading.remove(auctionId);
    lotErrors.remove(auctionId);
    notifyListeners();
  }

  Map<String, bool> lotLoading = {};
  Map<String, List<AuctionLot>> auctionLots = {};
  Map<String, String?> lotErrors = {};

  int _lotRequestId = 0;

  Future<void> fetchLotsByAuction(
      String auctionId, {String? search,}) async {
    final currentRequestId = ++_lotRequestId;

    lotLoading[auctionId] = true;
    lotErrors[auctionId] = null;
    notifyListeners();

    try {
      final encodedSearch = search != null ? Uri.encodeQueryComponent(search) : "";

      final url =
          "${ApiConstants.lotsByAuction}?_id=$auctionId"
          "${encodedSearch.isNotEmpty ? "&searchData=$encodedSearch" : ""}";

      final jsonData = await ApiClient().get(url);

      if (currentRequestId != _lotRequestId) return;

      if (jsonData != null && jsonData['code'] == 200) {
        final response = AuctionLotsResponse.fromJson(jsonData);

        auctionLots[auctionId] = response.data?.lots ?? [];
      } else {
        lotErrors[auctionId] = jsonData?['message'] ?? "Failed to load lots";
        auctionLots[auctionId] = [];
      }
    } catch (e) {
      if (currentRequestId != _lotRequestId) return;

      lotErrors[auctionId] = e.toString();
      auctionLots[auctionId] = [];
    }

    if (currentRequestId == _lotRequestId) {
      lotLoading[auctionId] = false;
      notifyListeners();
    }
  }

  Map<String, ProductDetails> productDetailsMap = {};
  Map<String, bool> productDetailsLoading = {};
  Map<String, String?> productDetailsErrors = {};


  bool isProductDetailsLoading(String productId) => productDetailsLoading[productId] ?? false;

  String? getProductDetailsError(String productId) => productDetailsErrors[productId];

  ProductDetails? getProductDetails(String productId) => productDetailsMap[productId];

  Future<void> fetchProductDetails(String productId) async {
    if (productDetailsLoading[productId] == true) return;

    productDetailsLoading[productId] = true;
    productDetailsErrors[productId] = null;
    notifyListeners();

    try {
      final jsonData = await ApiClient().get(
      // final jsonData = await callGetApi(
        "${ApiConstants.productDetails}?id=$productId",
      );

      if (jsonData != null && jsonData['code'] == 200) {
        final response = ProductDetailsResponse.fromJson(jsonData);
        productDetailsMap[productId] = response.data;
      } else {
        productDetailsErrors[productId] = jsonData?['message'] ?? "Failed to load product details";
      }
    } catch (e) {
      if (e is SocketException) {
        productDetailsErrors[productId] = "No internet connection";
      } else if (e is ClientException) {
        productDetailsErrors[productId] = "Unable to connect to server";
      } else {
        productDetailsErrors[productId] = "Something went wrong";
      }
    }

    productDetailsLoading[productId] = false;
    notifyListeners();
  }

  void clearProductDetails() {
    notifyListeners();
  }

  Map<String, LotDetails> lotDetailsMap = {};
  Map<String, bool> lotDetailsLoading = {};
  Map<String, String?> lotDetailsErrors = {};
  bool isLotDetailsLoading(String lotId) => lotDetailsLoading[lotId] ?? false;

  String? getLotDetailsError(String lotId) => lotDetailsErrors[lotId];

  LotDetails? getLotDetails(String lotId) => lotDetailsMap[lotId];

  Future<void> fetchLotDetails(String lotId, String auctionId) async {
    if (lotDetailsLoading[lotId] == true) return;

    lotDetailsLoading[lotId] = true;
    lotDetailsErrors[lotId] = null;
    notifyListeners();

    try {
      final jsonData = await ApiClient().get(
      // final jsonData = await callGetApi(
        "${ApiConstants.lotDetails}?id=$lotId&auctionId=$auctionId",
      );

      if (jsonData != null && jsonData['code'] == 200) {
        final response = LotDetailsResponse.fromJson(jsonData);
        lotDetailsMap[lotId] = response.data!;
      } else {
        lotDetailsErrors[lotId] = jsonData?['message'] ?? "Failed to load lot details";
      }
    } catch (e) {
      lotDetailsErrors[lotId] = e.toString();
    }

    lotDetailsLoading[lotId] = false;
    notifyListeners();
  }

  void clearLotDetails(String lotId) {
    lotDetailsMap.remove(lotId);
    lotDetailsLoading.remove(lotId);
    lotDetailsErrors.remove(lotId);
    notifyListeners();
  }

  Future<void> fetchBidHistory({
    required String auctionId,
    String? productId,
    String? lotId,
  }) async
  {

    _bidLoading(true);
    error = null;

    try {

      final queryParams = {
        "auctionId": auctionId,
        "productId": productId ?? "",
        "lotId": lotId ?? "",
      };

      final query = queryParams.entries.map((e) => "${e.key}=${e.value}").join("&");

      final url = "${ApiConstants.bidHistory}?$query";

      final jsonData = await ApiClient().get(url);
      // final jsonData = await callGetApi(url);

      if (jsonData != null && jsonData["code"] == 200) {

        final response = BidHistoryResponse.fromJson(jsonData);
        history = response.data;

      } else {
        error = jsonData?["message"];
      }

    } catch (e) {
      error = e.toString();
    }

    _bidLoading(false);
  }

}