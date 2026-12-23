import 'package:Galleria/core/services/navigation_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:Galleria/core/widgets/carousel_custom_cards.dart';
import 'package:Galleria/modules/Auctions/provider/auction_provider.dart';
import 'package:Galleria/modules/Auctions/upcoming_auctions/upcoming_auction_all/upcoming_auction_all.dart';
import 'package:Galleria/modules/Auctions/upcoming_auctions/upcoming_auction_screen/upcoming_auction_screen.dart';
import '../../../../core/widgets/customtext_fields.dart';

class UpcomingAuctionSection extends StatelessWidget {
  const UpcomingAuctionSection({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<AuctionProvider>(
      builder: (
        context,
        provider,
        _,
      ) {
        final auctions = provider.upcomingAuctions;
        final isLoading = provider.isLoadingUpcoming;

        if (!isLoading && auctions.isEmpty) {
          return const SizedBox.shrink();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 15),
            TitleActionRow(
              title: 'Upcoming Auctions',
              actionText: 'View All',
              onActionTap: () {
                NavigationService.push(const UpcomingAuctionAll());
              },
            ),
            CommonCarouselSection(
              sectionTitle: 'Upcoming Auctions',
              isLoading: isLoading,
              auctions: auctions,
              isUpcoming: true,
              onAuctionTap: (auction) {
                NavigationService.push(
                  UpcomingAuctionScreen(
                    appBarTitle: 'Upcoming Auctions',
                    auctionId: auction.id,
                    banner: auction.auctionImage,
                    endDate: auction.endDate,
                    startDate: auction.startDate,
                    youtubeUrl: auction.streamURL,
                    favouriteStatus: auction.isFavourite,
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
