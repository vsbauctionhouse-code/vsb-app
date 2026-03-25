import 'package:flutter/material.dart';
import '../../../core/api/api_service.dart';
import '../../../core/constant/api_url.dart';
import '../model/auction_model.dart';
import '../model/bid_history_model.dart';
import '../model/lot_details-model.dart';
import '../model/lot_model.dart';
import '../model/product_detail_model.dart';
import '../model/product_model.dart';

class AuctionProvider extends ChangeNotifier {
  bool isLoadingLive = false;
  bool isLoadingUpcoming = false;
  bool isLoadingPast = false;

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
      errorMessage = e.toString();
    }

    _setLoading(type, false);
    notifyListeners();
  }

  void _setLoading(String type, bool value) {
    if (type == "live") isLoadingLive = value;
    if (type == "upcoming") isLoadingUpcoming = value;
    if (type == "past") isLoadingPast = value;
  }


  /// ---------------- PRODUCTS (Better Structure) ----------------

  Map<String, bool> productLoading = {};
  Map<String, List<AuctionProduct>> auctionProducts = {};
  Map<String, String?> productErrors = {};
  Set<String> fetchedProductGroups = {};

  Future<void> fetchProductsByAuction(String auctionId) async {
    if (productLoading[auctionId] == true) return;

    productLoading[auctionId] = true;
    productErrors[auctionId] = null;
    notifyListeners();

    try {
      final jsonData = await ApiClient().get(
      // final jsonData = await callGetApi(
        "${ApiConstants.productsByAuction}?_id=$auctionId",
      );

      if (jsonData != null && jsonData['code'] == 200) {
        final response = AuctionProductsResponse.fromJson(jsonData);
        auctionProducts[auctionId] = response.data?.products ?? [];
      } else {
        productErrors[auctionId] =
            jsonData?['message'] ?? "Failed to load products";
        auctionProducts[auctionId] = [];
      }
    } catch (e) {
      productErrors[auctionId] = e.toString();
      auctionProducts[auctionId] = [];
    }

    productLoading[auctionId] = false;
    notifyListeners();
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

  /// Getter helpers
  List<AuctionProduct> getProducts(String auctionId) => auctionProducts[auctionId] ?? [];

  bool isProductLoading(String auctionId) => productLoading[auctionId] ?? false;

  String? getProductError(String auctionId) => productErrors[auctionId];

  void clearProducts(String auctionId) {
    auctionProducts.remove(auctionId);
    productLoading.remove(auctionId);
    productErrors.remove(auctionId);
    notifyListeners();
  }


  /// ---------------- LOTS (Same Scalable Structure) ----------------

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

  Future<void> fetchLotsByAuction(String auctionId) async {
    lotLoading[auctionId] = true;
    lotErrors[auctionId] = null;
    notifyListeners();

    try {
      final jsonData = await ApiClient().get(
      // final jsonData = await callGetApi(
        "${ApiConstants.lotsByAuction}?_id=$auctionId",
      );

      if (jsonData != null && jsonData['code'] == 200) {
        final response =
        AuctionLotsResponse.fromJson(jsonData);

        auctionLots[auctionId] =
            response.data?.lots ?? [];
      } else {
        lotErrors[auctionId] =
            jsonData?['message'] ?? "Failed to load lots";
        auctionLots[auctionId] = [];
      }
    } catch (e) {
      lotErrors[auctionId] = e.toString();
      auctionLots[auctionId] = [];
    }

    lotLoading[auctionId] = false;
    notifyListeners();
  }

  Map<String, ProductDetails> productDetailsMap = {};
  Map<String, bool> productDetailsLoading = {};
  Map<String, String?> productDetailsErrors = {};

  /// ---------------- PRODUCT DETAILS (GETTERS) ----------------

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
        productDetailsErrors[productId] =
            jsonData?['message'] ?? "Failed to load product details";
      }
    } catch (e) {
      productDetailsErrors[productId] = e.toString();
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

  Future<void> fetchLotDetails(String lotId) async {
    if (lotDetailsLoading[lotId] == true) return;

    lotDetailsLoading[lotId] = true;
    lotDetailsErrors[lotId] = null;
    notifyListeners();

    try {
      final jsonData = await ApiClient().get(
      // final jsonData = await callGetApi(
        "${ApiConstants.lotDetails}?id=$lotId",
      );

      if (jsonData != null && jsonData['code'] == 200) {
        final response = LotDetailsResponse.fromJson(jsonData);
        lotDetailsMap[lotId] = response.data!;
      } else {
        lotDetailsErrors[lotId] =
            jsonData?['message'] ?? "Failed to load lot details";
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
  }) async {

    _bidLoading(true);
    error = null;

    try {

      /// build query
      final queryParams = {
        "auctionId": auctionId,
        "productId": productId ?? "",
        "lotId": lotId ?? "",
      };

      final query = queryParams.entries
          .map((e) => "${e.key}=${e.value}")
          .join("&");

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