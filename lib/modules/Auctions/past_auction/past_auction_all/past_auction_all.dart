import '../../../auctions/provider/auction_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/common/navigation.dart';
import '../../../../core/constant/colors.dart';
import '../../../../core/widgets/carousel_custom_cards.dart';
import '../../../../core/widgets/custom_appbar.dart';

import '../../../auctions/upcoming_auctions/upcoming_auction_screen/upcoming_auction_screen.dart';


class PastAuctionAll extends StatefulWidget {
  const PastAuctionAll({super.key});

  @override
  State<PastAuctionAll> createState() => _PastAuctionAllState();
}

class _PastAuctionAllState extends State<PastAuctionAll> {

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auctionProvider = context.read<AuctionProvider>();
      auctionProvider.fetchAuctions("past");
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(
        title: "Past Auctions",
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
      //     "Past Auctions",
      //     style: TextStyle(fontSize: 18,fontWeight: FontWeight.w400,color: Colors.black),
      //   ),
      //   centerTitle: true,
      // ),
      backgroundColor: appWhite,
      body: Consumer<AuctionProvider>(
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
                showTime: false,
                onAuctionTap: () {
                  context.read<AuctionProvider>().fetchProductsByAuction(auction.id);
                  changeScreen(context,
                    UpcomingAuctionScreen(
                      appBarTitle: "Past Auctions",
                      auctionId: auction.id,
                      banner: auction.auctionImage,
                      endDate: auction.endDate,
                      youtubeUrl: auction.streamURL,
                    ),
                  );
                  },
              );
              },
          );
          },
      ),
    );
  }
}
