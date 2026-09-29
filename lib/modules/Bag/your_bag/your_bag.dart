import 'package:Galleria/core/services/navigation_service.dart';
import 'package:Galleria/core/utils/provider_ref.dart';
import 'package:Galleria/core/utils/run_after_build.dart';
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

  bool _hasDeliveryItem() {
    return bagBox.values.any(
      (item) => item.deliveryType == 'delivery',
    );
  }

  @override
  void initState() {
    super.initState();

    final cartProviders = cartProvider();

    runAfterBuild(() async {
      addressProvider().fetchUserAddresses();
      setState(() {});

      final items = bagBox.values.toList();
      final productIds = items.map((e) => e.productId).toList();

      if (productIds.isNotEmpty) {
        cartProviders.updateCart(productIds: productIds, bagBox: bagBox);
      }

      if (cartProviders.lastRemovedMessage != null) {
        ToastUtil.showToast(cartProviders.lastRemovedMessage!);
        cartProviders.clearMessage();
      }

      cmsProvider().fetchListingDetail();
    });
  }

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
            ],
          ),
        ),
      );
    }

    final totalPrice = context.watch<CartProvider>().cart?.data.totalPrice ?? 0;

    final addressProvider = context.watch<AddressProvider>();
    final selectedAddressId = addressProvider.selectedAddress?.id;
    final cartProvider = context.watch<CartProvider>();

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
              if (_hasDeliveryItem()) ...[
                const HeightGap(gap: 0.010),
                ShippingAddSection(),
              ],
              const HeightGap(gap: 0.010),
              TitleActionRow(
                title: "",
                actionText: "Add",
                onActionTap: () {
                  NavigationService.push(BuyNow());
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
              "$totalPrice INR",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Consumer<BuyNowProvider>(
                builder: (context, provider, _) {
                  return AppButton(
                      height: 40,
                      isLoading: provider.isPurchasing,
                      isDisabled: provider.isPurchasing,
                      text: "Proceed to Payment",
                      onTap: () async {
                        if (provider.isPurchasing) return;
                        if (addressId == null) {
                          ToastUtil.showToast('Please select address');
                          return;
                        }

                        final items = bagBox.values.toList();
                        final productIds =
                            items.map((e) => e.productId).toList();

                        if (productIds.isEmpty) {
                          ToastUtil.showToast('Your bag is empty');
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
                            ToastUtil.showErrorToast('Something went wrong');
                            return;
                          }

                          if (cart.data.outOfStock.isNotEmpty) {
                            final names = cart.data.outOfStock
                                .map((e) => e.productName)
                                .join(", ");
                            ToastUtil.showToast("Out of stock: $names");
                            return;
                          }

                          final validProductIds =
                              cart.data.inStock.map((e) => e.id).toList();

                          await buyNowProvider().purchaseBuyNow(
                            context: NavigationService.context!,
                            productIds: validProductIds,
                            addressId: addressId,
                          );
                        } catch (e) {
                          developerPrint(e);
                        } finally {
                          provider.setPurchasing(false);
                        }
                      });
                },
              ),
            )
          ],
        ),
      ),
    );
  }
}
