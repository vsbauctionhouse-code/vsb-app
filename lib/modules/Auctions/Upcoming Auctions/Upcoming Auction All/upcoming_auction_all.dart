import 'package:flutter/material.dart';

import '../../../../core/common/navigation.dart';
import '../../../../core/constant/app_assets.dart';
import '../../../../core/constant/colors.dart';
import '../../../../core/widgets/carousal_custom_cards widget.dart';
import '../../../../core/widgets/custom_back_buttons.dart';
import '../Upcoming Auction Screen/upcoming_auction_screen.dart';

class UpcomingAuctionAll extends StatefulWidget {
  const UpcomingAuctionAll({super.key});

  @override
  State<UpcomingAuctionAll> createState() => _UpcomingAuctionAllState();
}

class _UpcomingAuctionAllState extends State<UpcomingAuctionAll> {
  final List<Map<String, String>> auctions = List.generate(
    5,
        (index) => {
      "title": "Featured Auctions",
      "time": "1d 5h",
      "image": AppAssets.auctionBanner,
    },
  );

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
          "Upcoming Auctions",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
        centerTitle: true,
      ),
      backgroundColor: appWhite,
      body: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        itemCount: auctions.length,
        itemBuilder: (context, index) {
          final item = auctions[index];
          return AuctionCard(
            OnTap: (){
              // changeScreen(context, const UpcomingAuctionScreen(
              //   auctionId: '',
              //   appBarTitle: "Upcoming Auctions")
              // );
          },
            title: item["title"]!,
            time: item["time"]!,
            image: item["image"]!,
          );
        },
      ),
    );
  }
}
