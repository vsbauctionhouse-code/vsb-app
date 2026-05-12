import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/common/dimensions.dart';
import '../../../core/common/navigation.dart';
import '../../../core/common/toaster.dart';
import '../../../core/constant/colors.dart';
import '../../../core/network/api_helper.dart';
import '../../../core/widgets/carousel_custom_cards.dart';
import '../../../core/widgets/custom_appbar.dart';
import '../../../core/widgets/custom_buttons.dart';
import '../../../core/widgets/custom_rows.dart';
import '../../../core/widgets/customtext_fields.dart';
import '../../../core/widgets/shimmer_effects.dart';
import '../../authentication/hive_local_storage/cart_item.dart';
import '../../buy_now/provider/buy_now_provider.dart';
import '../../buy_now/view_all/buy_now.dart';
import '../../profile/address_book/provider/address_provider.dart';
import '../../profile/cms/provider/cms_provider.dart';
import '../provider/cart_provider.dart';

class YourBag extends StatefulWidget {
  const YourBag({super.key});

  @override
  State<YourBag> createState() => _YourBagState();
}

class _YourBagState extends State<YourBag> {
  final Box<CartItem> bagBox = Hive.box<CartItem>('cartBox');

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      context.read<AddressProvider>().fetchUserAddresses();

      final prefs = await SharedPreferences.getInstance();
      deliveryIndex = prefs.getInt("delivery_option");

      setState(() {});

      final items = bagBox.values.toList();
      final productIds = items.map((e) => e.productId).toList();

      if (productIds.isNotEmpty) {
        context
            .read<CartProvider>()
            .updateCart(productIds: productIds, bagBox: bagBox);
      }
    });
  }

  int? deliveryIndex;

  @override
  Widget build(BuildContext context) {
    final box = Hive.box<CartItem>('cartBox');

    if (box.values.isEmpty) {
      return Scaffold(
        backgroundColor: appWhite,
        appBar: const CustomAppBar(title: "Your Bag"),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.shopping_bag_outlined, size: 80, color: Colors.grey),
              const SizedBox(height: 16),
              const Text(
                "Your bag is empty",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                "Looks like you haven’t added anything yet",
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 20),
              // ElevatedButton(
              //   onPressed: () {
              //     replaceScreen(context, BuyNow());
              //   },
              //   child: const Text("Start Shopping"),
              // )
            ],
          ),
        ),
      );
    }

    final totalPrice = context.watch<CartProvider>().cart?.data.totalPrice ?? 0;

    final addressProvider = context.watch<AddressProvider>();
    final selectedAddressId = addressProvider.selectedAddress?.id;

    final cartProvider = context.watch<CartProvider>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (cartProvider.lastRemovedMessage != null) {
        showSnackBar(cartProvider.lastRemovedMessage!, context);
        cartProvider.clearMessage();
      }
      context.read<CMSProvider>().fetchListingDetail();
    });

    return Scaffold(
      backgroundColor: appWhite,
      appBar: const CustomAppBar(title: "Your Bag"),
      body: SingleChildScrollView(
        physics: NeverScrollableScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (deliveryIndex == 1) ...[
                const HeightGap(gap: 0.010),
                ShippingAddSection(),
              ],
              const HeightGap(gap: 0.010),
              TitleActionRow(
                title: "",
                actionText: "Add",
                onActionTap: () {
                  replaceScreen(context, BuyNow());
                },
              ),
              ValueListenableBuilder(
                valueListenable: box.listenable(),
                builder: (context, Box<CartItem> box, _) {
                  final items = box.values.toList();

                  if (cartProvider.isLoading) {
                    return buildCartListShimmer();
                  }

                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      return ImageRowSection(item: items[index]);
                    },
                  );
                },
              ),
              const HeightGap(gap: 0.020),
              ValueListenableBuilder(
                valueListenable: box.listenable(),
                builder: (context, Box<CartItem> box, _) {
                  final items = box.values.toList();

                  final filteredItems = items.where((item) {
                    return !cartProvider.outOfStockIds.contains(item.productId);
                  }).toList();

                  return BillingContainer(items: filteredItems);
                },
              ),
              const HeightGap(gap: 0.020),
              Consumer<CMSProvider>(
                builder: (context, provider, _) {
                  if (provider.isLoading) {
                    return buildContactInfoShimmer();
                  }

                  return Html(
                    data: provider.listingDetail?.contactInfo ?? "",
                  );
                },
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _bottomPriceBar(selectedAddressId, totalPrice),
    );
  }

  // @override
  // Widget build(BuildContext context) {
  //
  //   final totalPrice = context.watch<CartProvider>().cart?.data.totalPrice ?? 0;
  //   // double totalPrice = bagBox.values.fold(
  //   //   0,
  //   //       (sum, item) => sum + double.parse(item.price),
  //   // );
  //   final addressProvider = context.watch<AddressProvider>();
  //   final selectedAddressId = addressProvider.selectedAddress?.id;
  //
  //   final cartProvider = context.watch<CartProvider>();
  //
  //   WidgetsBinding.instance.addPostFrameCallback((_) {
  //     if (cartProvider.lastRemovedMessage != null) {
  //       showSnackBar(cartProvider.lastRemovedMessage!, context);
  //       cartProvider.clearMessage();
  //     }
  //     context.read<CMSProvider>().fetchListingDetail();
  //   });
  //
  //   return Scaffold(
  //     backgroundColor: appWhite,
  //     appBar: const CustomAppBar(
  //       title: "Your Bag",
  //     ),
  //     body: SingleChildScrollView(
  //       physics: NeverScrollableScrollPhysics(),
  //       child: Padding(
  //         padding: const EdgeInsets.symmetric(vertical: 12.0,horizontal: 12),
  //         child: Column(
  //           crossAxisAlignment: CrossAxisAlignment.start,
  //           children: [
  //             if (deliveryIndex == 1) ...[
  //               const HeightGap(gap: 0.010),
  //               ShippingAddSection(),
  //             ],
  //             const HeightGap(gap: 0.010),
  //             TitleActionRow(
  //               title: "",
  //               actionText: "Add",
  //               onActionTap: () {
  //                 replaceScreen(context, BuyNow());
  //               },
  //             ),
  //             ValueListenableBuilder(
  //               valueListenable: Hive.box<CartItem>('cartBox').listenable(),
  //               builder: (context, Box<CartItem> box, _) {
  //                 if(box.values.isEmpty){
  //                   return const Center(child: Text("Your bag is empty"));
  //                 }
  //
  //                 final items = box.values.toList();
  //
  //                 final cartProvider = context.watch<CartProvider>();
  //
  //                 if (cartProvider.isLoading) {
  //                   return const Center(child: CircularProgressIndicator());
  //                 }
  //                 if (kDebugMode) {
  //                   print("OUT OF STOCK IDS: ${cartProvider.outOfStockIds}");
  //                 }
  //
  //                 return ListView.builder(
  //                   shrinkWrap: true,
  //                   physics: const NeverScrollableScrollPhysics(),
  //                   itemCount: items.length,
  //                   itemBuilder: (context, index) {
  //                     final item = items[index];
  //
  //                     return ImageRowSection(item: item);
  //                   },
  //                 );
  //                 // return ListView.builder(
  //                 //   shrinkWrap: true,
  //                 //   physics: const NeverScrollableScrollPhysics(),
  //                 //   itemCount: items.length,
  //                 //   itemBuilder: (context, index) {
  //                 //     final item = items[index];
  //                 //
  //                 //     final isOutOfStock =
  //                 //     cartProvider.outOfStockIds.contains(item.productId);
  //                 //
  //                 //
  //                 //     print("Hive ID: ${item.productId}");
  //                 //     print("API IDS: ${cartProvider.outOfStockIds}");
  //                 //
  //                 //     return Stack(
  //                 //       children: [
  //                 //         Opacity(
  //                 //           opacity: isOutOfStock ? 0.4 : 1,
  //                 //           child: ImageRowSection(item: item),
  //                 //         ),
  //                 //
  //                 //         if (isOutOfStock)
  //                 //           Positioned.fill(
  //                 //             child: Container(
  //                 //               color: Colors.white.withOpacity(0.6),
  //                 //               child: Column(
  //                 //                 mainAxisAlignment: MainAxisAlignment.center,
  //                 //                 children: [
  //                 //                   const Text(
  //                 //                     "Out of Stock",
  //                 //                     style: TextStyle(
  //                 //                       color: Colors.red,
  //                 //                       fontWeight: FontWeight.bold,
  //                 //                     ),
  //                 //                   ),
  //                 //                   const SizedBox(height: 6),
  //                 //
  //                 //                   GestureDetector(
  //                 //                     onTap: () {
  //                 //                       final keyToRemove = bagBox.keys.firstWhere(
  //                 //                             (key) =>
  //                 //                         bagBox.get(key)?.productId == item.productId,
  //                 //                         orElse: () => null,
  //                 //                       );
  //                 //
  //                 //                       if (keyToRemove != null) {
  //                 //                         bagBox.delete(keyToRemove);
  //                 //                       }
  //                 //                     },
  //                 //                     child: const Text(
  //                 //                       "Remove",
  //                 //                       style: TextStyle(
  //                 //                         decoration: TextDecoration.underline,
  //                 //                         color: Colors.black,
  //                 //                       ),
  //                 //                     ),
  //                 //                   )
  //                 //                 ],
  //                 //               ),
  //                 //             ),
  //                 //           ),
  //                 //       ],
  //                 //     );
  //                 //   },
  //                 // );
  //               },
  //             ),
  //             const HeightGap(gap: 0.020),
  //
  //             ValueListenableBuilder(
  //               valueListenable: Hive.box<CartItem>('cartBox').listenable(),
  //               builder: (context, Box<CartItem> box, _) {
  //                 final items = box.values.toList();
  //
  //                 final cartProvider = context.watch<CartProvider>();
  //
  //                 final filteredItems = items.where((item) {
  //                   return !cartProvider.outOfStockIds.contains(item.productId);
  //                 }).toList();
  //
  //                 return BillingContainer(
  //                   items: filteredItems,
  //                 );
  //               },
  //             ),
  //             const HeightGap(gap: 0.020),
  //             Consumer<CMSProvider>(
  //               builder: (context, provider, _) {
  //
  //                 if (provider.isLoading) {
  //                   return const Center(child: CircularProgressIndicator());
  //                 }
  //
  //                 return Html(
  //                   data: provider.listingDetail?.contactInfo ?? "",
  //                 );
  //               },
  //             ),
  //             // Text(
  //             //   "Have any questions?",
  //             //   style: TextStyle(
  //             //     fontSize: 16,
  //             //     color: Colors.black,
  //             //     fontWeight: FontWeight.w600,
  //             //   ),
  //             // ),
  //             // const HeightGap(gap: 0.0030),
  //             // Text(
  //             //   "It has survived not  only five centuries, but also the leap into electronic typesetting,  remaining essentially unchanged. ",
  //             //   style: TextStyle(fontSize: 13,color: Colors.black,fontWeight: FontWeight.w400),
  //             // ),
  //             // const HeightGap(gap: 0.010),
  //             // Row(
  //             //   children: [
  //             //     Image.asset(
  //             //       AppAssets.call,
  //             //       height: 20,width: 20,
  //             //     ),
  //             //     SizedBox(width: 10),
  //             //     Text(
  //             //       "+44 09876543210",
  //             //       style: TextStyle(
  //             //         fontSize: 14,
  //             //         color: Colors.black,
  //             //         fontWeight: FontWeight.w400,
  //             //       ),
  //             //     ),
  //             //   ],
  //             // ),
  //             // const HeightGap(gap: 0.010),
  //             // Row(
  //             //   children: [
  //             //     Image.asset(
  //             //       AppAssets.call,
  //             //       height: 20,width: 20,
  //             //     ),
  //             //     SizedBox(width: 10),
  //             //     Text(
  //             //       "+44 09876543210",
  //             //       style: TextStyle(
  //             //         fontSize: 14,color: Colors.black,fontWeight: FontWeight.w400),
  //             //     ),
  //             //   ],
  //             // ),
  //             // const HeightGap(gap: 0.010),
  //             // Row(
  //             //   children: [
  //             //     Image.asset(
  //             //       AppAssets.sms,
  //             //       height: 20,width: 20,
  //             //     ),
  //             //     SizedBox(width: 10),
  //             //     Text(
  //             //       "example123@gmail.com",
  //             //       style: TextStyle(
  //             //         fontSize: 14,color: Colors.black,fontWeight: FontWeight.w400),
  //             //     ),
  //             //   ],
  //             // ),
  //             // const HeightGap(gap: 0.30),
  //           ],
  //         ),
  //       ),
  //     ),
  //     bottomNavigationBar: _bottomPriceBar(selectedAddressId, totalPrice),
  //   );
  // }
  Widget _bottomPriceBar(String? addressId, int totalPrice) {
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: appWhite,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 8,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Row(
          children: [
            Text(
              "$totalPrice INR", // "${widget.price} INR",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Consumer<BuyNowProvider>(
                builder: (context, provider, _) {
                  if (provider.isPurchasing) {
                    return Container(
                      height: 40,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.black,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      ),
                    );
                  }

                  return AppButton(
                      height: 40,
                      isLoading: provider.isPurchasing,
                      isDisabled: provider.isPurchasing,
                      text: "Proceed to Payment",
                      onTap: () async {
                        if (provider.isPurchasing) return;
                        if (addressId == null) {
                          showSnackBar("Please select address", context);
                          return;
                        }

                        final items = bagBox.values.toList();
                        final productIds =
                            items.map((e) => e.productId).toList();

                        if (productIds.isEmpty) {
                          showSnackBar("Your bag is empty", context);
                          return;
                        }
                        try {
                          provider.setPurchasing(true);
                          final cartProvider = context.read<CartProvider>();

                          await cartProvider.updateCart(
                            productIds: productIds,
                            bagBox: bagBox,
                          );

                          final cart = cartProvider.cart;

                          if (cart == null) {
                            showSnackBar("Something went wrong", context);
                            return;
                          }

                          if (cart.data.outOfStock.isNotEmpty) {
                            final names = cart.data.outOfStock
                                .map((e) => e.productName)
                                .join(", ");

                            showSnackBar("Out of stock: $names", context);
                            return;
                          }

                          final validProductIds =
                              cart.data.inStock.map((e) => e.id).toList();

                          await context.read<BuyNowProvider>().purchaseBuyNow(
                                context: context,
                                productIds: validProductIds,
                                addressId: addressId,
                              );
                        } catch (e) {
                          developerPrint(e);
                        } finally {
                          provider.setPurchasing(false);
                        }
                      }
                      // onTap: () {
                      //   if (addressId == null) {
                      //     showSnackBar("Please select address", context);
                      //     return;
                      //   }
                      //
                      //   final items = bagBox.values.toList();
                      //
                      //   print("ITEM COUNT: ${items.length}");
                      //   print("RAW ITEMS: $items");
                      //
                      //   final productIds = items.map((e) => e.productId).toList();
                      //
                      //   print("PRODUCT IDS: $productIds");
                      //
                      //
                      //   if (productIds.isEmpty) {
                      //     showSnackBar("Your bag is empty", context);
                      //     return;
                      //   }
                      //
                      //   context.read<BuyNowProvider>().purchaseBuyNow(
                      //     context: context,
                      //     productIds: productIds,
                      //     addressId: addressId,
                      //   );
                      // }
                      );
                },
              ),
            )
          ],
        ),
      ),
    );
  }
}
