import 'package:Galleria/core/services/navigation_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:Galleria/core/widgets/carousel_custom_cards.dart';
import 'package:Galleria/modules/auctions/past_auction/past_auction_all/past_auction_all.dart';
import 'package:Galleria/modules/auctions/provider/auction_provider.dart';
import 'package:Galleria/modules/auctions/upcoming_auctions/upcoming_auction_screen/upcoming_auction_screen.dart';
import '../../../../core/widgets/customtext_fields.dart';

class PastAuctionSection extends StatelessWidget {
  const PastAuctionSection({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<AuctionProvider>(
      builder: (context, provider, _,) {
        final auctions = provider.pastAuctions;
        final isLoading = provider.isLoadingPast;

        if (!isLoading && auctions.isEmpty) {
          return const SizedBox.shrink();
        }

        return Column(
          crossAxisAlignment:
          CrossAxisAlignment.start,
          children: [
            TitleActionRow(
              title: 'Past Auctions',
              actionText: 'View All',
              onActionTap: () {
                NavigationService.push(const PastAuctionAll());
              },
            ),

            CommonCarouselSection(
              sectionTitle: 'Past Auctions',
              isLoading: isLoading,
              auctions: auctions,
              showTime: false,

              onAuctionTap: (auction) {
                context.read<AuctionProvider>().fetchProductsByAuction(auction.id,);

                NavigationService.push(
                  UpcomingAuctionScreen(
                    appBarTitle:
                    'Past Auctions',
                    auctionId: auction.id,
                    banner:
                    auction.auctionImage,
                    endDate:
                    auction.endDate,
                    youtubeUrl:
                    auction.streamURL,
                  ),
                );
              },
            ),

            const SizedBox(height: 20),
          ],
        );
      },
    );
  }
}