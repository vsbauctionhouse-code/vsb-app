import 'package:Galleria/core/services/navigation_service.dart';
import 'package:Galleria/core/utils/provider_ref.dart';
import 'package:Galleria/core/utils/run_after_build.dart';
import 'package:Galleria/core/widgets/custom_statusbar_screen.dart';
import 'package:Galleria/modules/profile/favourites/provider/favourite_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/common/navigation.dart';
import '../../../core/constant/app_assets.dart';
import '../../../core/constant/colors.dart';
import '../../../core/widgets/carousel_custom_cards.dart';
import '../../../core/widgets/custom_appbar.dart';
import '../../../core/widgets/custom_buttons.dart';
import '../../buy_now/detail_page/buyDetail_page.dart';

class Favourites extends StatefulWidget {
  const Favourites({super.key});

  @override
  State<Favourites> createState() => _FavouritesState();
}

class _FavouritesState extends State<Favourites> {

  @override
  void initState() {
    super.initState();
    runAfterBuild(()async{await favouriteProvider().fetchFavourites();});
  }

  @override
  Widget build(BuildContext context) {
    return CustomStatusbarScreen(
      navigationColor: appWhite,
      child: Scaffold(
        appBar: const CustomAppBar(
          title: "Favourites",
        ),
        backgroundColor: appWhite,
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Column(
            children: [
              // const SizedBox(height: 10),
              // SearchFilterRow(
              //   onChanged: (value) {},
              //   onFilterTap: () {},
              // ),
              Expanded(
                child: Consumer<FavouriteProvider>(
                  builder: (context, provider, _) {
                    if (provider.isLoading) {
                      return const Center(child: CustomProgressIndicator());
                    }

                    final favourites = provider.favouriteModel?.data ?? [];

                    if (favourites.isEmpty) {
                      return const Center(child: Text("No favourites available"));
                    }

                    return ScrollConfiguration(
                      behavior: ScrollConfiguration.of(context).copyWith(
                        scrollbars: false,
                      ),
                      child: GridView.builder(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.symmetric(horizontal: 4,vertical: 10),
                        itemCount: favourites.length,
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 10,
                          mainAxisExtent: 214,
                        ),
                        itemBuilder: (context, index) {
                          final item = favourites[index].product;

                          String image = item.productPhotos.isNotEmpty
                              ? item.productPhotos.first
                              : AppAssets.fruitBasket;

                          bool isFav = favourites.any((e) => e.product.id == item.id);

                          return BuyNowCard(
                            image: image,
                            timerText: "",
                            isFavourite: isFav,
                            onFavouriteTap: () {

                              provider.toggleFavourite(
                                context: NavigationService.context!,
                                productId: item.id,
                                isFav: isFav,
                              );
                            },
                            title: item.productName,
                            estimate: "Price",
                            estAmount: "${item.sellPrice} INR",
                            onTap: () {
                              changeScreen(
                                context,
                                BuyDetailPage(
                                  productId: item.id,
                                  price: item.sellPrice.toString(),
                                  isActive: item.isActive,
                                ),
                              );
                            },
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}