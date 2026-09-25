import 'package:Galleria/core/services/navigation_service.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:Galleria/core/common/toaster.dart';
import 'package:Galleria/core/constant/app_assets.dart';
import 'package:Galleria/core/services/storage_service.dart';
import 'package:Galleria/core/widgets/carousel_custom_cards.dart';
import 'package:Galleria/core/widgets/custom_buttons.dart';
import 'package:Galleria/modules/authentication/hive_local_storage/cart_item.dart';
import 'package:Galleria/modules/bag/your_bag/your_bag.dart';
import 'package:Galleria/modules/buy_now/detail_page/buyDetail_page.dart';
import 'package:Galleria/modules/buy_now/provider/buy_now_provider.dart';
import 'package:Galleria/modules/buy_now/view_all/buy_now.dart';
import 'package:Galleria/modules/profile/favourites/provider/favourite_provider.dart';
import '../../../../core/widgets/custom_appbar.dart';
import '../../../../core/widgets/customtext_fields.dart';

class BuyNowSection extends StatefulWidget {
  const BuyNowSection({super.key,});

  @override
  State<BuyNowSection> createState() => _BuyNowSectionState();
}

class _BuyNowSectionState
    extends State<BuyNowSection> {
  final  _storage  = StorageService.instance;

  final Box<CartItem> _cartBox = Hive.box<CartItem>('cartBox');

  static const String _deliveryOptionKey = StorageKeys.deliveryOption;
  bool _isGuestUser = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadGuestStatus();
  }

  Future<void> _loadGuestStatus() async {
    final value = _storage.getBool(
      StorageKeys.isGuestUser,
    );

    if (!mounted) return;

    if (_isGuestUser != (value ?? false)) {
      setState(() {
        _isGuestUser = value ?? false;
      });
    }
  }

  bool _requireLogin() {
    if (!_isGuestUser) {
      return false;
    }
    showLoginRequiredDialog();
    return true;
  }

  bool _isInCart(String productId) {
    return _cartBox.values.any(
          (item) => item.productId == productId,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<BuyNowProvider>(
      builder: (context, provider, _) {
        if (provider.homeBuyNowLoading) {
          return const SizedBox.shrink();
        }

        if (provider.homeBuyNowList.isEmpty) {
          return const SizedBox.shrink();
        }

        if (provider.errorMessage != null) {
          return const SizedBox.shrink();
        }

        return Column(
          children: [
            TitleActionRow(
              title: 'Buy Now',
              actionText: 'View All',
              onActionTap: () {
                NavigationService.push(
                  const BuyNow(),
                );
              },
            ),

            const SizedBox(height: 10),

            _buildProducts(provider),
          ],
        );
      },
    );
  }


  // @override
  // Widget build(BuildContext context) {
  //   return Column(
  //     children: [
  //       TitleActionRow(
  //         title: 'Buy Now',
  //         actionText: 'View All',
  //         onActionTap: () {
  //          NavigationService.push(const BuyNow());
  //         },
  //       ),
  //
  //       const SizedBox(height: 10),
  //
  //       Consumer<BuyNowProvider>(
  //         builder: ( context, provider, _,) {
  //           if (provider.homeBuyNowLoading) {
  //             return const SizedBox(
  //               height: 285,
  //               child: Center(
  //                 child: CustomProgressIndicator(),
  //               ),
  //             );
  //           }
  //
  //           if (provider.errorMessage != null) {
  //             return SizedBox(
  //               height: 285,
  //               child: Center(
  //                 child: Text(
  //                   provider.errorMessage!,
  //                 ),
  //               ),
  //             );
  //           }
  //
  //           if (provider.homeBuyNowList.isEmpty) {
  //             return const SizedBox(
  //               height: 285,
  //               child: Center(
  //                 child: Text(
  //                   'No Buy Now items available',
  //                 ),
  //               ),
  //             );
  //           }
  //
  //           return _buildProducts(provider);
  //         },
  //       ),
  //     ],
  //   );
  // }

  Widget _buildProducts( BuyNowProvider provider,) {
    return Consumer<FavouriteProvider>(
      builder: ( context, favouriteProvider, _,) {
        return ValueListenableBuilder<Box<CartItem>>(
          valueListenable: _cartBox.listenable(),
          builder: ( context, cartBox, _,) {
            final items = provider.homeBuyNowList;

            return SizedBox(
              height: 285,
              child: ListView.separated(
                scrollDirection:
                Axis.horizontal,
                padding: EdgeInsets.zero,
                itemCount: items.length,
                separatorBuilder: (_, __) =>
                const SizedBox(width: 10,),
                itemBuilder: ( context, index,) {
                  final item = items[index];
                  final isAdded = cartBox.values.any((cartItem) => cartItem.productId == item.id,);
                  final isFavourite = favouriteProvider.favouriteModel?.data.any((favourite) => favourite.product.id == item.id,) ?? false;
                  return CommonItemCard(
                    image: item.productPhotos.isNotEmpty ? item.productPhotos.first : AppAssets.fruitBasket,
                    title: item.productName,
                    label: 'Price',
                    amount: '${item.sellPrice} INR',
                    buttonText: !item.isActive ? 'Unavailable' : isAdded ? 'Go to Bag' : 'Buy Now',
                    isDisabled: !item.isActive,
                    isFavourite: isFavourite,

                    onFavouriteTap: () {
                      if (_requireLogin()) {
                        return;
                      }
                      favouriteProvider.toggleFavourite(context: context, productId: item.id, isFav: isFavourite,);
                    },

                    onTap: () {
                      NavigationService.push(BuyDetailPage(productId: item.id, price: '${item.sellPrice}', isActive: item.isActive,),);
                    },

                    onButtonTap: () {
                      _handleBuyButton(item);
                    },
                  );
                },
              ),
            );
          },
        );
      },
    );
  }

  void _handleBuyButton(dynamic item) {
    if (_requireLogin()) {
      return;
    }

    if (!item.isActive) {
      ToastUtil.showToast(
        'This product is unavailable',
      );
      return;
    }

    if (_isInCart(item.id)) {
      NavigationService.push(const YourBag(),);
      return;
    }

    _openDeliverySheet(item);
  }

  Future<void> _openDeliverySheet(dynamic item,) async {

    var selectedIndex = _storage.getInt(_deliveryOptionKey,) ?? -1;

    if (!mounted) return;

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape:
      const RoundedRectangleBorder(
        borderRadius:
        BorderRadius.vertical(
          top: Radius.circular(16),
        ),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState,) {
            return Padding(padding:
              const EdgeInsets.fromLTRB(12, 16, 12, 20,),
              child: Column(
                mainAxisSize:
                MainAxisSize.min,
                children: [
                  DeliveryOptionSection(
                    selectedIndex: selectedIndex,
                    onChanged: (index) async {
                      setModalState(() { selectedIndex = index;});

                StorageService.instance.setInt(
                        _deliveryOptionKey, index,
                      );
                    },
                  ),

                  const SizedBox(
                    height: 20,
                  ),

                  AppButton(
                    text: 'Continue', onTap:
                    selectedIndex == -1 ? null : () {
                      final deliveryType = selectedIndex == 0 ? 'pickup' : 'delivery';

                      _addToCart(
                        item: item,
                        deliveryType: deliveryType,
                      );

                      Navigator.of(sheetContext,).pop();
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _addToCart({
    required dynamic item,
    required String deliveryType,
  }) {
    if (_isInCart(item.id)) {
      NavigationService.push(const YourBag());
      return;
    }

    _cartBox.add(
      CartItem(
        productId: item.id,
        name: item.productName,
        price: '${item.sellPrice}',
        photo:
        item.productPhotos.isNotEmpty ? item.productPhotos.first : '', deliveryType: deliveryType,
      ),
    );

    ToastUtil.showToast(
      'Added to bag',
    );
  }
}