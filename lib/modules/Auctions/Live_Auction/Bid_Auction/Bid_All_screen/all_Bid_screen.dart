import 'package:Galleria/core/constant/app_assets.dart';
import 'package:Galleria/core/constant/colors.dart';
import 'package:flutter/material.dart';
import '../../../../../core/widgets/live_auction_itemcard.dart';

class AllBidScreen extends StatefulWidget {
  const AllBidScreen({super.key});

  @override
  State<AllBidScreen> createState() => _AllBidScreenState();
}

class _AllBidScreenState extends State<AllBidScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appWhite,
      body: SingleChildScrollView(
        child: Column(
          children: [
            BidItemCard(
              image: "assets/images/ProductBanner.png",
              title: "A 27-piece coffee service, The Seagull, Bing & Grøndahl, Denmark.",
              lastbid: "Last Bid",
              amount: "500 INR",
              yourbid: "Your Bid",
              buttonText: "Bid Now",
              status: "You Win",
              bidAmount:  "500 INR",
              onButtonTap: () {
                // print("Bid clicked on item");
                },
              onFavouriteTap: () {
                // print("Favourite clicked on item");
                },
            ),
            BidItemCard(
              image: AppAssets.fruitBasket,
              title: "A 27-piece coffee service, The Seagull, Bing & Grøndahl, Denmark.",
              lastbid: "Last Bid",
              amount: "500 INR",
              yourbid: "Your Bid",
              buttonText: "Bid Now",
              status: "You Loss",
              bidAmount:  "500 INR",
              onButtonTap: () {
                // print("Bid clicked on item");
              },
              onFavouriteTap: () {
                // print("Favourite clicked on item");
              },
            ),
            BidItemCard(
              image: "assets/images/ProductBanner.png",
              title: "A 27-piece coffee service, The Seagull, Bing & Grøndahl, Denmark.",
              lastbid: "Last Bid",
              amount: "500 INR",
              yourbid: "Your Bid",
              buttonText: "Bid Now",
              status: "You Win",
              bidAmount:  "500 INR",
              onButtonTap: () {
                // print("Bid clicked on item");
              },
              onFavouriteTap: () {
                // print("Favourite clicked on item");
              },
            ),
            BidItemCard(
              image: AppAssets.fruitBasket,
              title: "A 27-piece coffee service, The Seagull, Bing & Grøndahl, Denmark.",
              lastbid: "Last Bid",
              amount: "500 INR",
              yourbid: "Your Bid",
              buttonText: "Bid Now",
              status: "You Loss",
              bidAmount:  "500 INR",
              onButtonTap: () {
                // print("Bid clicked on item");
              },
              onFavouriteTap: () {
                // print("Favourite clicked on item");
              },
            ),
          ],
        ),
      ),
    );
  }
}
