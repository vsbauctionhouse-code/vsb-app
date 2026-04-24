import 'package:flutter/material.dart';

import '../../../../core/api/api_service.dart';
import '../../../../core/constant/api_url.dart';
import '../model/about_us_model.dart';
import '../model/faq_model.dart';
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

  List<PurchaseHistoryItem> purchaseHistory = [];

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

  Future<void> fetchPurchaseHistory() async {
    _setLoading(true);
    errorMessage = null;

    try {
      final jsonData = await ApiClient().get(ApiConstants.purchaseHistory);
      // final jsonData = await callGetApi(ApiConstants.purchaseHistory);

      if (jsonData == null) {
        errorMessage = "No response from server";
      }
      else if (jsonData['code'] == 200) {

        final response = PurchaseHistoryResponse.fromJson(jsonData);

        purchaseHistory = response.data;
      }
      else {
        errorMessage = jsonData['message'] ?? "Something went wrong";
      }

    } catch (e) {
      errorMessage = e.toString();
    }

    _setLoading(false);
  }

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

}