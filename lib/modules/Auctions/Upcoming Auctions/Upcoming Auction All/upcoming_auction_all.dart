import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/common/navigation.dart';
import '../../../../core/constant/colors.dart';
import '../../../../core/widgets/carousal_custom_cards widget.dart';
import '../../../../core/widgets/custom_appbar.dart';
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(
        title: "Upcoming Auctions",
      ),
      backgroundColor: appWhite,
      body:  Consumer<AuctionProvider>(
          builder: (context, provider, _) {
            if (provider.isLoadingUpcoming) {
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
            final auctions = provider.upcomingAuctions;
            if (auctions.isEmpty) {
              return const Center(
                child: Text("No upcoming auctions found"),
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
                        startDate: auction.startDate,
                        youtubeUrl: auction.streamURL,
                        favouriteStatus: auction.isFavourite,
                      ),
                    );
                    },
                );
                },
            );
          }
          ),
    );
  }
}
