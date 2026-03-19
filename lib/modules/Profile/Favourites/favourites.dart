import 'package:Galleria/modules/Profile/Favourites/provider/favourite_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/common/navigation.dart';
import '../../../core/constant/app_assets.dart';
import '../../../core/constant/colors.dart';
import '../../../core/widgets/carousal_custom_cards widget.dart';
import '../../../core/widgets/custom_appbar.dart';
import '../../../core/widgets/customtext_fields.dart';
import '../../Buy Now/Detail_Page/buyDetail_page.dart';

class Favourites extends StatefulWidget {
  const Favourites({super.key});

  @override
  State<Favourites> createState() => _FavouritesState();
}

class _FavouritesState extends State<Favourites> {

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FavouriteProvider>().fetchFavourites(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(
        title: "Favourites",
      ),
      // appBar: AppBar(
      //   backgroundColor: appWhite,
      //   elevation: 0,
      //   scrolledUnderElevation: 0,
      //   leadingWidth: 44,
      //   leading: const Padding(
      //     padding: EdgeInsets.only(left: 8),
      //     child: CustomBackButtons(),
      //   ),
      //   title: const Text(
      //     "Favourites",
      //     style: TextStyle(fontSize: 18,fontWeight: FontWeight.w400,color: Colors.black),
      //   ),
      //   centerTitle: true,
      // ),
      backgroundColor: appWhite,

      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10.0,horizontal: 10),
          child: Column(
            children: [
              SearchFilterRow(
                onChanged: (value) { },
                onFilterTap: () { },
              ),

              SizedBox(height: 10,),
              Consumer<FavouriteProvider>(
                  builder: (context, provider, _) {
                    if (provider.isLoading) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final favourites = provider.favouriteModel?.data ?? [];

                    if (favourites.isEmpty) {
                      return const Center(child: Text("No favourites available"));
                    }
                    final favProvider = context.watch<FavouriteProvider>();

                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      itemCount: favourites.length,

                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 10,
                          mainAxisExtent: 214
                      ),
                      itemBuilder: (context, index) {
                        final item = favourites[index].product;

                        String image = item.productPhotos.isNotEmpty
                            ? item.productPhotos.first
                            : AppAssets.fruitBasket;

                        bool isFav = favProvider.favouriteModel?.data
                            .any((e) => e.product.id == item.id) ??
                            false;

                        return BuyNowCard(
                          image: image,
                          timerText: "",
                          isFavourite: isFav,
                          onFavouriteTap: () {
                            favProvider.toggleFavourite(
                              context: context,
                              productId: item.id,
                              isFav: isFav,
                            );
                          },
                          title: item.productName,
                          estimate: "Price",
                          estAmount: "₹${item.sellPrice}",
                          onTap: () {
                            changeScreen(context, BuyDetailPage(
                              productId: item.id,
                              price: item.sellPrice.toString(),
                              isActive: true,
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