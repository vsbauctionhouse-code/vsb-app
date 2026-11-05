import 'package:flutter/material.dart';

import '../../../../core/api/api_service.dart';
import '../../../../core/constant/api_url.dart';
import '../model/about_us_model.dart';
import '../model/accknowlegement_details_model.dart';
import '../model/faq_model.dart';
import '../model/invoice_history_model.dart';
import '../model/listing_detail.dart';
import '../model/privacy_policy_model.dart';
import '../model/purchase_history_model.dart';
import '../model/terms_condition_model.dart';

class CMSProvider extends ChangeNotifier {

  bool isLoading = false;
  String? errorMessage;

  List<Faq> faqs = [];
  String aboutDescription = "";
  String termsConditionDescription = "";
  String privacyPolicyDescription = "";
  ListingDetailData? listingDetail;
  AccknowlegementDetailsModel? acknowledgementDetail;


  List<PurchaseHistoryItem> purchaseHistory = [];
  List<InvoiceHistoryData> invoiceHistory = [];

  void _setLoading(bool value) {
    isLoading = value;
    notifyListeners();
  }


  Future<void> fetchFaqs() async {

    _setLoading(true);
    errorMessage = null;

    try {
      final jsonData = await ApiClient().get(ApiConstants.faq);
      //final jsonData = await callGetApi(ApiConstants.faq);

      if (jsonData == null) {
        errorMessage = "No response from server";
      }
      else if (jsonData['code'] == 200) {

        final response = FaqResponse.fromJson(jsonData);
        faqs = response.data;

      }
      else {
        errorMessage = jsonData['message'] ?? "Something went wrong";
      }

    } catch (e) {
      errorMessage = e.toString();
    }

    _setLoading(false);
  }

  Future<void> fetchAboutUs() async {
    _setLoading(true);
    errorMessage = null;

    try {

      final jsonData = await ApiClient().get(ApiConstants.aboutUs);
      // final jsonData = await callGetApi(ApiConstants.aboutUs);

      if (jsonData == null) {
        errorMessage = "No response from server";
      }
      else if (jsonData['code'] == 200) {

        final response = AboutResponse.fromJson(jsonData);
        aboutDescription = response.data?.description ?? "";

      }
      else {
        errorMessage = jsonData['message'] ?? "Something went wrong";
      }

    } catch (e) {
      errorMessage = e.toString();
    }

    _setLoading(false);
  }

  Future<void> fetchTermsCondition() async {
    _setLoading(true);
    errorMessage = null;

    try {
      final jsonData = await ApiClient().get(ApiConstants.termsCondition);
      // final jsonData = await callGetApi(ApiConstants.termsCondition);

      if (jsonData == null) {
        errorMessage = "No response from server";
      }
      else if (jsonData['code'] == 200) {

        final response = TermsConditionResponse.fromJson(jsonData);

        termsConditionDescription =
            response.data?.description ?? "";
      }
      else {
        errorMessage = jsonData['message'] ?? "Something went wrong";
      }

    } catch (e) {
      errorMessage = e.toString();
    }

    _setLoading(false);
  }

  final Set<String> _loadedTypes = {};
  final Set<String> _loadingTypes = {};
  final Map<String, String?> _historyErrors = {};

  bool isHistoryLoading(String type) => _loadingTypes.contains(type);
  bool isHistoryLoaded(String type) => _loadedTypes.contains(type);
  String? historyError(String type) => _historyErrors[type];

  Future<void> fetchPurchaseHistory({
    required String type,
    bool force = false,
  }) async {
    if (_loadingTypes.contains(type)) return;
    if (!force && _loadedTypes.contains(type)) return;

    _loadingTypes.add(type);
    _historyErrors[type] = null;
    notifyListeners();

    try {
      final jsonData =
      await ApiClient().get('${ApiConstants.purchaseHistory}?type=$type');

      if (jsonData == null) {
        _historyErrors[type] = "No response from server";
      } else if (jsonData['code'] == 200) {
        if (type == 'INVOICE_HISTORY') {
          invoiceHistory = InvoiceHistoryModel.fromJson(jsonData).data;
        } else {
          purchaseHistory = PurchaseHistoryResponse.fromJson(jsonData).data;
        }
        _loadedTypes.add(type);
      } else {
        _historyErrors[type] = jsonData['message'] ?? "Something went wrong";
      }
    } catch (e) {
      _historyErrors[type] = e.toString();
    }

    _loadingTypes.remove(type);
    notifyListeners();
  }

  void resetHistory() {
    _loadedTypes.clear();
    _loadingTypes.clear();
    _historyErrors.clear();
    purchaseHistory = [];
    invoiceHistory = [];
  }

  // Future<void> fetchPurchaseHistory({required String type}) async {
  //   _setLoading(true);
  //   errorMessage = null;
  //
  //   try {
  //     final jsonData = await ApiClient().get('${ApiConstants.purchaseHistory}?type=$type');
  //     // final jsonData = await callGetApi(ApiConstants.purchaseHistory);
  //
  //     if (jsonData == null) {
  //       errorMessage = "No response from server";
  //     }
  //     else if (jsonData['code'] == 200) {
  //
  //       if (type == 'INVOICE_HISTORY') {
  //         invoiceHistory = InvoiceHistoryModel.fromJson(jsonData).data;
  //       } else {
  //         purchaseHistory = PurchaseHistoryResponse.fromJson(jsonData).data;
  //       }
  //
  //       // final response = PurchaseHistoryResponse.fromJson(jsonData);
  //       // purchaseHistory = response.data;
  //     }
  //     else {
  //       errorMessage = jsonData['message'] ?? "Something went wrong";
  //     }
  //
  //   } catch (e) {
  //     errorMessage = e.toString();
  //   }
  //
  //   _setLoading(false);
  // }

  Future<void> fetchPrivacyPolicy() async {
    _setLoading(true);
    errorMessage = null;

    try {
      final jsonData = await ApiClient().get(ApiConstants.privacyPolicy);
      // final jsonData = await callGetApi(ApiConstants.privacyPolicy);

      if (jsonData == null) {
        errorMessage = "No response from server";
      }
      else if (jsonData['code'] == 200) {

        final response = PrivacyPolicyResponse.fromJson(jsonData);

        privacyPolicyDescription = response.data ?? "";
      }
      else {
        errorMessage = jsonData['message'] ?? "Something went wrong";
      }

    } catch (e) {
      errorMessage = e.toString();
    }

    _setLoading(false);
  }

  Future<void> fetchListingDetail() async {
    _setLoading(true);
    errorMessage = null;

    try {
      final jsonData = await ApiClient().get(ApiConstants.listDetail);
      // final jsonData = await callGetApi(ApiConstants.listDetail);

      if (jsonData == null) {
        errorMessage = "No response from server";
      }
      else if (jsonData['code'] == 200) {

        final response = ListingDetailResponse.fromJson(jsonData);

        listingDetail = response.data;

      }
      else {
        errorMessage = jsonData['message'] ?? "Something went wrong";
      }

    } catch (e) {
      errorMessage = e.toString();
    }

    _setLoading(false);
  }



  Future<void> fetchAcknowledgementDetail() async {
    _setLoading(true);
    errorMessage = null;

    try {
      final jsonData = await ApiClient().get(ApiConstants.getAcknowlege);

      if (jsonData == null) {
        errorMessage = "No response from server";
      } else if (jsonData['code'] == 200) {
        acknowledgementDetail =
            AccknowlegementDetailsModel.fromJson(jsonData);
      } else {
        errorMessage = jsonData['message'] ?? "Something went wrong";
      }
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      _setLoading(false);
    }
  }

}