import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/common/navigation.dart';
import '../../../core/constant/app_assets.dart';
import '../../../core/constant/colors.dart';
import '../../../core/widgets/carousal_custom_cards widget.dart';
import '../../../core/widgets/custom_back_buttons.dart';
import '../../../core/widgets/customtext_fields.dart';
import '../../Buy Now/Detail_Page/buyDetail_page.dart';
import '../../Buy Now/provider/buyNow_provider.dart';

class Favourites extends StatefulWidget {
  const Favourites({super.key});

  @override
  State<Favourites> createState() => _FavouritesState();
}

class _FavouritesState extends State<Favourites> {

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<BuyNowProvider>().fetchBuyNowList();
    });
  }

  bool isFav = false;
  @override
  Widget build(BuildContext context) {
    return Scaffold(

      appBar: AppBar(
        backgroundColor: appWhite,
        elevation: 0,
        scrolledUnderElevation: 0,
        leadingWidth: 44,
        leading: const Padding(
          padding: EdgeInsets.only(left: 8),
          child: CustomBackButtons(),
        ),
        title: const Text(
          "Favourites",
          style: TextStyle(fontSize: 18,fontWeight: FontWeight.w400,color: Colors.black),
        ),
        centerTitle: true,
      ),
      backgroundColor: appWhite,

      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10.0,horizontal: 10),
          child: Column(
            children: [
              SearchFilterRow(
                onChanged: (value) {
                  // search logic
                },
                onFilterTap: () {

                },
              ),

              SizedBox(height: 10,),
              Consumer<BuyNowProvider>(
                  builder: (context, provider, _) {
                    if (provider.isLoading) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (provider.errorMessage != null) {
                      return Center(child: Text(provider.errorMessage!));
                    }

                    if (provider.buyNowList.isEmpty) {
                      return const Center(
                          child: Text("No Buy Now items available"));
                    }

                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      itemCount: provider.buyNowList.length,

                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 10,
                          mainAxisExtent: 213
                      ),
                      itemBuilder: (context, index) {
                        final item = provider.buyNowList[index];
                        return BuyNowCard(
                          image:  item.productPhotos.isNotEmpty
                              ? item.productPhotos.first
                              : AppAssets.fruitBasket,
                          timerText: "",
                          isFavourite: isFav,
                          onFavouriteTap: () {
                            setState(() {
                              isFav = !isFav;
                            });
                          },
                          title: item.productName,
                          estimate: "Price",
                          estAmount: "₹ ${item.sellPrice}",
                          onTap: () {
                            changeScreen(context, BuyDetailPage(
                              productId: item.id,
                              price: item.sellPrice,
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