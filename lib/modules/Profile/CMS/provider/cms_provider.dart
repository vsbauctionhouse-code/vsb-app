import 'package:flutter/material.dart';

import '../../../../core/api/api_service.dart';
import '../../../../core/constant/api_url.dart';
import '../model/aboutUs_model.dart';
import '../model/faq_model.dart';
import '../model/purchaseHistory_model.dart';
import '../model/terms_condition_model.dart';

class CMSProvider extends ChangeNotifier {

  bool isLoading = false;
  String? errorMessage;

  List<Faq> faqs = [];
  String aboutDescription = "";
  String termsConditionDescription = "";

  List<PurchaseHistoryItem> purchaseHistory = [];

  void _setLoading(bool value) {
    isLoading = value;
    notifyListeners();
  }


  Future<void> fetchFaqs() async {

    _setLoading(true);
    errorMessage = null;

    try {

      final jsonData = await callGetApi(
        ApiConstants.faq,
      );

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

      final jsonData = await callGetApi(ApiConstants.aboutUs);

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
      final jsonData = await callGetApi(ApiConstants.termsCondition);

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
      final jsonData =
      await callGetApi(ApiConstants.purchaseHistory);

      if (jsonData == null) {
        errorMessage =  jsonData['message'] ?? "Something went wrong";
      }
      else if (jsonData['code'] == 200) {

        final response =
        PurchaseHistoryResponse.fromJson(jsonData);

        purchaseHistory = response.data;
      }
      else {
        errorMessage =
            jsonData['message'] ?? "Something went wrong";
      }

    } catch (e) {
      errorMessage = e.toString();
    }

    _setLoading(false);
  }
}