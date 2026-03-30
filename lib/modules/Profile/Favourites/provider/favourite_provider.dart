import 'package:flutter/material.dart';
import '../../../../core/api/api_service.dart';
import '../../../../core/common/toaster.dart';
import '../../../../core/constant/api_url.dart';
import '../model/favourite_model.dart';

class FavouriteProvider extends ChangeNotifier {

  FavouriteModel? favouriteModel;
  bool isLoading = false;

  Future<void> fetchFavourites(BuildContext context) async {

    isLoading = true;
    notifyListeners();
    final response = await ApiClient().get(ApiConstants.favouriteProducts);
    // final response = await callGetApi(ApiConstants.favouriteProducts);

    if (response != null) {
      if (response['code'] == 200) {
        favouriteModel = FavouriteModel.fromJson(response);
      } else {
        showSnackBar(response['message'], context);
      }
    }

    isLoading = false;
    notifyListeners();
  }

  Future<void> toggleFavourite({
    required BuildContext context,
    required String productId,
    required bool isFav,
  }) async {
    if (favouriteModel != null) {
      if (isFav) {
        favouriteModel!.data.removeWhere((e) => e.product.id == productId);
      } else {
        favouriteModel!.data.add(
          FavouriteData(
            id: productId,
            product: Product(
              id: productId,
              productName: "",
              productPhotos: [],
              sellPrice: 0,
              isActive: false,
            ),
          ),
        );
      }

      notifyListeners();
    }

    final endpoint = isFav
        ? ApiConstants.removeFavourite
        : ApiConstants.addFavourite;

    try {
      final json = await ApiClient().post(endpoint,{"productId": productId},);


      if (json["code"] != 200 && json["code"] != 201) {
        _rollbackFavourite(productId, isFav);

        if (context.mounted) {
          showSnackBar(json["message"], context);
        }
      }
    } catch (e) {

      _rollbackFavourite(productId, isFav);

      if (context.mounted) {
        showSnackBar("Something went wrong", context);
      }
    }
  }

  void _rollbackFavourite(String productId, bool wasFav) {
    if (favouriteModel == null) return;

    if (wasFav) {

      favouriteModel!.data.add(
        FavouriteData(
          id: productId,
          product: Product(
            id: productId,
            productName: "",
            productPhotos: [],
            sellPrice: 0,
            isActive: false,
          ),
        ),
      );
    } else {

      favouriteModel!.data.removeWhere((e) => e.product.id == productId);
    }

    notifyListeners();
  }

}