import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/common/navigation.dart';
import '../../../../core/constant/colors.dart';
import '../../../../core/widgets/carousal_custom_cards widget.dart';
import '../../../../core/widgets/custom_appbar.dart';
import '../../provider/auction_provider.dart';
import '../Live_Auction_Screen/live_auctions.dart';

class LiveAuctionAll extends StatefulWidget {
  const LiveAuctionAll({super.key});

  @override
  State<LiveAuctionAll> createState() => _LiveAuctionAllState();
}

class _LiveAuctionAllState extends State<LiveAuctionAll> {

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auctionProvider = context.read<AuctionProvider>();
      auctionProvider.fetchAuctions("live");
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(
        title:  "Live Auctions",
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
      //     "Live Auctions",
      //     style: TextStyle(fontSize: 18,fontWeight: FontWeight.w400,color: Colors.black),
      //   ),
      //   centerTitle: true,
      // ),
      backgroundColor: appWhite,
      body: Consumer<AuctionProvider>(
        builder: (context, provider, _) {
          if (provider.isLoadingLive) {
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

          final auctions = provider.liveAuctions;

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
                  changeScreen(
                    context,
                    LiveAuctions(
                      auctionId: auction.id,
                      banner: auction.auctionImage,
                      endDate: auction.endDate,
                      youtubeUrl: auction.streamURL,
                      favouriteStatus: auction.isFavourite,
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

