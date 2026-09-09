import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/common/navigation.dart';
import '../../../../core/constant/colors.dart';
import '../../../../core/widgets/carousel_custom_cards.dart';
import '../../../../core/widgets/custom_appbar.dart';
import '../../../../core/widgets/custom_buttons.dart';
import '../../provider/auction_provider.dart';
import '../live_auction_screen/live_auction_screen.dart';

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
      backgroundColor: appWhite,
      body: Consumer<AuctionProvider>(
        builder: (context, provider, _) {
          final auctions = provider.liveAuctions;

          if (provider.isLoadingLive) {
            return const Center(
              child: CustomProgressIndicator(),
            );
          }

          if (provider.errorMessage != null) {
            return Center(
              child: Text(
                provider.errorMessage!,
                style: const TextStyle(color: themeRed),
              ),
            );
          }

      // return   Text("No live auctions found ksjdahfbjsjnk ${auctions.length}",style: TextStyle(color: themeBlack),);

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

