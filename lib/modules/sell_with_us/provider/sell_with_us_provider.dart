import 'dart:io';
import 'package:Galleria/core/services/navigation_service.dart';
import 'package:Galleria/modules/dashboard/views/dashboard_tab_screen.dart';
import 'package:flutter/material.dart';
import '../../../core/api/api_service.dart';
import '../../../core/common/toaster.dart';
import '../../../core/constant/api_url.dart';
import '../model/category_model.dart';
import '../model/subcategory_model.dart';

class SellWithUsProvider extends ChangeNotifier {

  List<CategoryModel> categoryList = [];
  List<SubCategoryModel> subCategoryList = [];

  bool isLoading = false;
  bool isSubLoading = false;
  bool isSubmitting = false;

  Future<void> fetchSellCategories() async {

    isLoading = true;
    notifyListeners();

    try {
      final jsonData = await ApiClient().get(ApiConstants.category);
      // final jsonData = await callGetApi(ApiConstants.category);

      if (jsonData != null && jsonData["code"] == 200) {
        List list = jsonData["data"];

        categoryList =list.map((e) => CategoryModel.fromJson(e)).toList();
      }
    } catch (e) {
      debugPrint("Category error: $e");
    }

    isLoading = false;
    notifyListeners();
  }


  Future<void> fetchSubCategories(String categoryId) async {
    isSubLoading = true;
    notifyListeners();

    try {
      final jsonData = await ApiClient().get("${ApiConstants.subCategory}?categoryId=$categoryId");

      if (jsonData != null && jsonData["code"] == 200) {
        List list = jsonData["data"];

        subCategoryList =
            list.map((e) => SubCategoryModel.fromJson(e)).toList();
      } else {
        subCategoryList = [];
      }
    } catch (e) {
      debugPrint("SubCategory error: $e");
      subCategoryList = [];
    }

    isSubLoading = false;
    notifyListeners();
  }

  void clearSubCategories() {
    subCategoryList = [];
    notifyListeners();
  }

  Future<void> addUserProduct({
    required BuildContext context,
    required String categoryId,
    required String country,
    required String acquiredFrom,
    required String listingPeriod,
    required String description,
    required String endPoint,
    required List<File> photos,
  }) async
  {

    isSubmitting = true;
    notifyListeners();

    Map<String, String> body = {
      "categoryId": categoryId,
      "country": country,
      "acquiredFrom": acquiredFrom,
      "listingPeriod": listingPeriod,
      "description": description,
    };

    Map<String, List<File>> files = {
      "photos": photos,
    };

    try {

      await callMultiplePostApi(
        ApiConstants.sellUs(endPoint: endPoint),
        context,
        body,
        filesWithKeys: files,
        onSuccess: (data) {

          debugPrint("Product added: $data");

          if (context.mounted) {
            showSnackBar(
              "Product submitted successfully",
              context,
              isSuccess: true,
            );

            NavigationService.pushAndRemoveUntil(DashboardTabScreen());
          }
        },
      );

    } catch (e) {
      debugPrint("Submit error: $e");

      if (context.mounted) {
        showSnackBar("Submission failed", context, isError: true);
      }
    }

    isSubmitting = false;
    notifyListeners();
  }
}