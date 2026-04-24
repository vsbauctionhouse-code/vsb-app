import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../../../core/api/api_service.dart';
import '../../../core/constant/api_url.dart';
import '../../authentication/hive_local_storage/cart_item.dart';
import '../model/updateCart_model.dart';

class CartProvider with ChangeNotifier {
  UpdateCartModel? _cart;
  bool _isLoading = false;

  UpdateCartModel? get cart => _cart;
  bool get isLoading => _isLoading;

  String? _lastRemovedMessage;
  String? get lastRemovedMessage => _lastRemovedMessage;

  List<String> _outOfStockIds = [];
  List<String> get outOfStockIds => _outOfStockIds;

  void clearMessage() {
    _lastRemovedMessage = null;
  }

  Future<void> updateCart({
    required List<String> productIds,
    required Box<CartItem> bagBox,
  }) async
  {
    _isLoading = true;
    notifyListeners();

    try {
      final url =
          "${ApiConstants.updateCart}?productIds=${jsonEncode(productIds)}";

      print("🔥 UPDATE CART URL: $url");

      final response = await ApiClient().get(url);
      // final response = await callGetApi(url);

      if (response != null) {
        _cart = UpdateCartModel.fromJson(response);

        // ✅ STEP 1: Extract in-stock IDs
        final inStockIds =
        _cart!.data.inStock.map((e) => e.id).toList();

        // ✅ STEP 2: Backend out-of-stock
        final apiOutOfStock =
        _cart!.data.outOfStock.map((e) => e.id).toList();

        // ✅ STEP 3: Detect missing المنتجات
        final computedOutOfStock = productIds
            .where((id) => !inStockIds.contains(id))
            .toList();

        _outOfStockIds = {
          ...apiOutOfStock,
          ...computedOutOfStock,
        }.toList();

        print("🔥 OUT OF STOCK IDS: $_outOfStockIds");

        // ✅ STEP 4: REMOVE FROM HIVE + COLLECT NAMES
        List<String> removedNames = [];

        for (var id in _outOfStockIds) {
          CartItem? foundItem;

          try {
            foundItem = bagBox.values.firstWhere(
                  (e) => e.productId == id,
            );
          } catch (e) {
            foundItem = null;
          }

          if (foundItem != null) {
            removedNames.add(foundItem.name);
          }

          dynamic keyToRemove;

          try {
            keyToRemove = bagBox.keys.firstWhere(
                  (key) => bagBox.get(key)?.productId == id,
            );
          } catch (e) {
            keyToRemove = null;
          }

          if (keyToRemove != null) {
            bagBox.delete(keyToRemove);
          }
        }

        // ✅ STEP 5: SET USER MESSAGE
        if (removedNames.isNotEmpty) {
          _lastRemovedMessage =
          "${removedNames.join(", ")} removed (no longer available)";
        }

        // ✅ STEP 6: SYNC VALID ITEMS WITH SERVER
        for (var product in _cart!.data.inStock) {
          dynamic key;

          try {
            key = bagBox.keys.firstWhere(
                  (k) => bagBox.get(k)?.productId == product.id,
            );
          } catch (e) {
            key = null;
          }

          if (key != null) {
            final item = bagBox.get(key);

            if (item != null) {
              item.price = product.sellPrice.toString();
              item.name = product.productName;
              item.photo = product.productPhotos.isNotEmpty
                  ? product.productPhotos.first
                  : "";

              item.save(); // 🔥 IMPORTANT
            }
          }
        }
      }
    } catch (e) {
      debugPrint("❌ Cart Error: $e");
    }

    _isLoading = false;
    notifyListeners();
  }

  void clearCart() {
    notifyListeners();
  }
}