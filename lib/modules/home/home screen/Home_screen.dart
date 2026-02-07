import 'package:Galleria/core/constant/app_assets.dart';
import 'package:Galleria/modules/Live%20Auction/Live%20Auction%20Screen/live_auctions.dart';
import 'package:Galleria/modules/home/notification%20screen/notification_screen.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';

import '../../../core/widgets/FilterBottomSheet.dart';
import '../../../core/widgets/carousal_custom_containers widget.dart';
import '../../../core/widgets/customtext_fields.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {

  final List<String> sliderImages = [
    AppAssets.auctionBanner,
    AppAssets.auctionBanner,
    AppAssets.auctionBanner,
  ];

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
              child: FilterBottomSheet(scrollController: scrollController),
            );
          },
        );
      },
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 2,
        automaticallyImplyLeading: false,
        titleSpacing: 0,

        title: Row(
          children: [
            const SizedBox(width: 12),
            const CircleAvatar(
              radius: 18,
              backgroundImage: AssetImage(AppAssets.userColor),
            ),

            const SizedBox(width: 10),

            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: const [
                Text(
                  'Hello User Name 👋',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Let’s Make a Bid!',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
          ],
        ),

        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: InkWell(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const NotificationScreen(),
                  ),
                );
              },
              borderRadius: BorderRadius.circular(30),
              child: Image.asset(AppAssets.bellIcon,
                height: 28,
                width: 28,
              ),
            ),
          ),
        ],
      ),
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
                  openFilterBottomSheet(context);
                },
              ),
              SizedBox(height: 12,),
              TitleActionRow(
                title: "Live Auctions",
                actionText: "View All",
                onActionTap: () {
                  // Navigate
                },
              ),
              CommonCarouselSection(
                title: "Featured Auctions",
                images: sliderImages,
                bottomText: "1d 5h",
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const LiveAuctions(),
                    ),
                  );
                },
              ),
              SizedBox(height: 20,),
              TitleActionRow(
                title: "Upcoming Auctions",
                actionText: "View All",
                onActionTap: () {
                  // Navigate
                },
              ),
              CommonCarouselSection(
                title: "Featured Auctions",
                images: sliderImages,
                bottomText: "1d 5h",
              ),
              SizedBox(height: 20,),
              TitleActionRow(
                title: "Past Auctions",
                actionText: "View All",
                onActionTap: () {
                  // Navigate
                },
              ),
              CommonCarouselSection(
                title: "Featured Auctions",
                images: sliderImages,
                bottomText: "1d 5h",
              ),
              SizedBox(height: 20,),
              TitleActionRow(
                title: "Buy Now",
                actionText: "View All",
                onActionTap: () {
                  // Navigate
                },
              ),
              SizedBox(height: 6,),
              SizedBox(
                height: 285,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.zero, // 👈 FIX
                  itemCount: 5, // number of items
                  separatorBuilder: (context, index) => const SizedBox(width: 10),
                  itemBuilder: (context, index) {
                    return CommonItemCard(
                      image: AppAssets.fruitBasket,
                      title: "Vintage Watch Collection",
                      label: "Current Bid",
                      amount: "500 INR",
                      buttonText: "Buy Now",
                      onButtonTap: () {
                        print("Bid clicked on item $index");
                      },
                      onFavouriteTap: () {
                        print("Favourite clicked on item $index");
                      },
                    );
                  },
                ),
              ),
              SizedBox(height: 20,),
              TitleActionRow(
                title: "Categories",
                actionText: "View All",
                onActionTap: () {
                  // Navigate
                },
              ),
              SizedBox(height: 10,),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 6),
                itemCount: 4, // number of categories
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 0.72, // tweak for card height
                ),
                itemBuilder: (context, index) {
                  return CommonCategoryCard(
                    image: AppAssets.fruitBasket,
                    title: "Automobiles",
                    label: "48 items",
                  );
                },
              ),
              SizedBox(height: 10,),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const HomeScreen()),
                    );
                  },

                  style: ElevatedButton.styleFrom(backgroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    "Sell item with us",
                    style: TextStyle(fontSize: 16,color: Colors.white,fontWeight: FontWeight.w500),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
