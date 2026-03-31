import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/Launcher/app_launcher.dart';
import '../../../core/common/navigation.dart';
import '../../../core/constant/app_assets.dart';
import '../../../core/constant/colors.dart';
import '../../../core/widgets/Filter_BottomSheet.dart';
import '../../../core/widgets/carousal_custom_cards widget.dart';
import '../../../core/widgets/custom_appbar.dart';
import '../../../core/widgets/customtext_fields.dart';
import '../../../core/widgets/shimmer_effects.dart';
import '../../Profile/Favourites/provider/favourite_provider.dart';
import '../Detail_Page/buyDetail_page.dart';
import '../provider/buyNow_provider.dart';

class BuyNow extends StatefulWidget {
  const BuyNow({super.key});

  @override
  State<BuyNow> createState() => _BuyNowState();
}

class _BuyNowState extends State<BuyNow> {

  bool isGuestUser = false;

  final TextEditingController _searchController = TextEditingController();

  Timer? _debounce;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async{

      final prefs = await SharedPreferences.getInstance();

      setState(() {
        isGuestUser = prefs.getBool(PrefKeys.isGuestUser) ?? false;
      });
      context.read<BuyNowProvider>().fetchBuyNowList();
      context.read<FavouriteProvider>().fetchFavourites(context);
    });
  }

  void openFilterBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return DraggableScrollableSheet(
          initialChildSize: 0.75,
          minChildSize: 0.5,
          maxChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: FilterBottomSheet(scrollController: scrollController, isBuyNow: true,),
            );
          },
        );
      },
    );
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(
        title:  "Buy Now",
      ),
      backgroundColor: appWhite,

      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10.0,horizontal: 10),
          child: Column(
            children: [
              SearchFilterRow(
                controller: _searchController,
                onChanged: (value) {
                  if (_debounce?.isActive ?? false) _debounce!.cancel();
                  _debounce = Timer(const Duration(milliseconds: 500), () {
                    context.read<BuyNowProvider>().fetchBuyNowList(search:value);
                  });
                },
                onFilterTap: () {
                  openFilterBottomSheet(context);
                },
              ),

              SizedBox(height: 10,),
              Consumer<BuyNowProvider>(
                  builder: (context, provider, _) {
                    if (provider.isLoading) {
                      return buildBuyNowShimmer();
                    }

                    if (provider.errorMessage != null) {
                      return Center(child: Text(provider.errorMessage!));
                    }

                    if (provider.buyNowList.isEmpty) {
                      return const Center(
                          child: Text("No Buy Now items available"));
                    }

                    final favProvider = context.watch<FavouriteProvider>();

                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      itemCount: provider.buyNowList.length,

                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 10,
                          mainAxisExtent: 214
                      ),
                      itemBuilder: (context, index) {
                        final item = provider.buyNowList[index];

                        bool isFav = favProvider.favouriteModel?.data
                            .any((e) => e.product.id == item.id) ??false;
                        return BuyNowCard(
                          image:  item.productPhotos.isNotEmpty
                              ? item.productPhotos.first
                              : AppAssets.imageNotFound,
                          timerText: "",
                          isFavourite: isFav,
                          onFavouriteTap: () {
                            if (isGuestUser) {
                              showLoginRequiredDialog(context);
                            } else {
                              favProvider.toggleFavourite(
                                context: context,
                                productId: item.id,
                                isFav: isFav,
                              );
                            }
                          },
                          title: item.productName,
                          estimate: "Price",
                          estAmount: "${item.sellPrice} INR",
                          onTap: () {
                            changeScreen(context, BuyDetailPage(
                              productId: item.id,
                              price: "${item.sellPrice}",
                              isActive: item.isActive,
                            ));
                            },
                        );
                        },
                    );
                  })
            ],
          ),
        ),
      ),
    );
  }
}
