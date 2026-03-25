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

    final response = await callGetApi(ApiConstants.favouriteProducts);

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

    /// 1️⃣ Instant UI update
    if (favouriteModel != null) {

      if (isFav) {
        favouriteModel!.data.removeWhere((e) => e.product.id == productId);
      } else {

        favouriteModel!.data.add(
          FavouriteData(
            id: productId, // temporary id
            product: Product(
              id: productId,
              productName: "",
              productPhotos: [],
              sellPrice: 0,
              isActive: false
            ),
          ),
        );

      }

      notifyListeners();
    }

    /// 2️⃣ Call API in background
    final endpoint = isFav
        ? ApiConstants.removeFavourite
        : ApiConstants.addFavourite;

    await callPostApi(
      endpoint,
      context,
      {"productId": productId},
      onSuccess: (json) {

        if (json["code"] != 200 && json["code"] != 201) {
          showSnackBar(json["message"], context);
        }

      },
    );
  }
}