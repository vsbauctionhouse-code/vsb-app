import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/common/navigation.dart';
import '../../../../core/constant/app_assets.dart';
import '../../../../core/constant/colors.dart';
import '../../../../core/widgets/carousal_custom_cards widget.dart';
import '../../../../core/widgets/custom_back_buttons.dart';
import '../../provider/auction_provider.dart';
import '../Upcoming Auction Screen/upcoming_auction_screen.dart';

class UpcomingAuctionAll extends StatefulWidget {
  const UpcomingAuctionAll({super.key});

  @override
  State<UpcomingAuctionAll> createState() => _UpcomingAuctionAllState();
}

class _UpcomingAuctionAllState extends State<UpcomingAuctionAll> {

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auctionProvider = context.read<AuctionProvider>();
      auctionProvider.fetchAuctions("upcoming");
    });
  }
  // final List<Map<String, String>> auctions = List.generate(
  //   5,
  //       (index) => {
  //     "title": "Featured Auctions",
  //     "time": "1d 5h",
  //     "image": AppAssets.auctionBanner,
  //   },
  // );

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
      body:  Consumer<AuctionProvider>(
          builder: (context, provider, _) {
            if (provider.isLoadingPast) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }
            if (provider.errorMessage != null) {
              return Center(
                child: Text(
                  provider.errorMessage!,
                  style: const TextStyle(color: Colors.red),
                ),
              );
            }
            final auctions = provider.pastAuctions;
            if (auctions.isEmpty) {
              return const Center(
                child: Text("No live auctions found"),
              );
            }
            return ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              itemCount: auctions.length,
              itemBuilder: (context, index) {
                final auction = auctions[index];
                return AuctionCard(
                  auction: auction,
                  onAuctionTap: () {
                    context.read<AuctionProvider>().fetchProductsByAuction(auction.id);
                    changeScreen(context,
                      UpcomingAuctionScreen(
                        appBarTitle: "Upcoming Auctions",
                        auctionId: auction.id,
                        banner: auction.auctionImage,
                        endDate: auction.endDate,
                      ),
                    );
                    },
                );
                },);}
      ),
    );

  }
}
