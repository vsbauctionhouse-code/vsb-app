import 'dart:io';
import 'package:flutter/material.dart';
import '../../../core/api/api_service.dart';
import '../../../core/common/navigation.dart';
import '../../../core/common/toaster.dart';
import '../../../core/constant/api_url.dart';
import '../../home/home_screen/page/Home_screen.dart';
import '../model/category_model.dart';

class SellWithUsProvider extends ChangeNotifier {

  List<CategoryModel> categoryList = [];
  bool isLoading = false;

  Future<void> fetchSellCategories() async {

    isLoading = true;
    notifyListeners();

    try {

      final jsonData = await callGetApi(ApiConstants.category);

      if (jsonData != null && jsonData["code"] == 200) {

        List list = jsonData["data"];

        categoryList = list
            .map((e) => CategoryModel.fromJson(e))
            .toList();
      }

    } catch (e) {
      debugPrint("Category error: $e");
    }

    isLoading = false;
    notifyListeners();
  }
  Future<void> addUserProduct({
    required BuildContext context,
    required String categoryId,
    required String country,
    required String city,
    required String listingPeriod,
    required String description,
    required List<File> photos,
  }) async {

    Map<String, String> body = {
      "categoryId": categoryId,
      "country": country,
      "city": city,
      "listingPeriod": listingPeriod,
      "description": description,
    };

    Map<String, List<File>> files = {
      "photos": photos,
    };

    await callMultiplePostApi(
      ApiConstants.addUserProduct,
      context,
      body,
      filesWithKeys: files,
      onSuccess: (data) {

        debugPrint("Product added: $data");


        if (context.mounted) {
          showSnackBar("Product submitted successfully", context);
          replaceScreen(context, const HomeScreen());
        }

      },
    );
  }
}