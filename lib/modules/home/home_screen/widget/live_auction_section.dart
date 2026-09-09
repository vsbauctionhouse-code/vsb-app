import 'package:Galleria/core/services/navigation_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:Galleria/core/widgets/carousel_custom_cards.dart';
import 'package:Galleria/modules/auctions/live_auction/live_auction_all/live_auction_all.dart';
import 'package:Galleria/modules/auctions/live_auction/live_auction_screen/live_auction_screen.dart';
import 'package:Galleria/modules/auctions/provider/auction_provider.dart';
import '../../../../core/widgets/customtext_fields.dart';

class LiveAuctionSection extends StatelessWidget {
  const LiveAuctionSection({super.key,});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuctionProvider>(
      builder: (context, provider, _,) {
        final auctions = provider.liveAuctions;
        final isLoading = provider.isLoadingLive;

        if (!isLoading && auctions.isEmpty) {
          return const SizedBox.shrink();
        }

        return Column(
          crossAxisAlignment:
          CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 15),

            TitleActionRow(
              title: 'Live Auctions',
              actionText: 'View All',
              onActionTap: () {
                NavigationService.push(const LiveAuctionAll());
              },
            ),

            CommonCarouselSection(
              sectionTitle: 'Live Auctions',
              isLoading: isLoading,
              auctions: auctions,

              onAuctionTap: (auction) {
                context.read<AuctionProvider>().fetchProductsByAuction(auction.id,);
                NavigationService.push(
                  LiveAuctions(
                  auctionId: auction.id,
                  banner: auction.auctionImage,
                  endDate: auction.endDate,
                  youtubeUrl: auction.streamURL,
                  favouriteStatus: auction.isFavourite,
                ),);
              },
            ),
          ],
        );
      },
    );
  }
}