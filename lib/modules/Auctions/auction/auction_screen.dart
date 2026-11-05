import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/common/custom_tab_bar.dart';
import '../../../core/common/dimensions.dart';
import '../../../core/constant/colors.dart';
import '../../../core/services/navigation_service.dart';
import '../../../core/utils/provider_ref.dart';
import '../../../core/utils/run_after_build.dart';
import '../../../core/widgets/custom_appbar.dart';
import '../../../core/widgets/carousel_custom_cards.dart';

import '../../../core/widgets/custom_buttons.dart';
import '../../auctions/provider/auction_provider.dart';
import '../../auctions/live_auction/live_auction_screen/live_auction_screen.dart';
import '../../auctions/upcoming_auctions/upcoming_auction_screen/upcoming_auction_screen.dart';

class AuctionScreen extends StatefulWidget {
  const AuctionScreen({super.key, this.isTab = false});

  final bool isTab;

  @override
  State<AuctionScreen> createState() => _AuctionScreenState();
}

class _AuctionScreenState extends State<AuctionScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();

    _tabController = TabController(length: 3, vsync: this);

    _tabController.addListener(() {
      if (!_tabController.indexIsChanging && mounted) {
        setState(() {});
      }
    });

    runAfterBuild(() async {
      final provider = auctionProvider();

      await Future.wait([
        provider.fetchAuctions('live'),
        provider.fetchAuctions('upcoming'),
        provider.fetchAuctions('past'),
      ]);
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appWhite,
      appBar: CustomAppBar(
        title: 'Auction',
        onBack: () {
          if (widget.isTab) {
            bottomTabsProvider().currentIndex = 0;
          } else {
            NavigationService.pop();
          }
        },
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const HeightGap(gap: 0.01),

          CustomTabBar(
            controller: _tabController,
            tabs: const [
              'Live Auction',
              'Upcoming Auction',
              'Past Auction',
            ],
            onTabTap: (index) {
              setState(() {});
            },
          ),

          Expanded(
            child: Consumer<AuctionProvider>(
              builder: (context, provider, _) {
                switch (_tabController.index) {
                  case 0:
                    return _buildAuctionList(
                      auctions: provider.liveAuctions,
                      isLoading: provider.isLoadingLive,
                      type: 'live',
                    );

                  case 1:
                    return _buildAuctionList(
                      auctions: provider.upcomingAuctions,
                      isLoading: provider.isLoadingUpcoming,
                      type: 'upcoming',
                    );

                  case 2:
                    return _buildAuctionList(
                      auctions: provider.pastAuctions,
                      isLoading: provider.isLoadingPast,
                      type: 'past',
                    );

                  default:
                    return const SizedBox.shrink();
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAuctionList({
    required dynamic auctions,
    required bool isLoading,
    required String type,
  }) {
    if (isLoading) {
      return const Center(
        child: CustomProgressIndicator(),
      );
    }

    if (auctions.isEmpty) {
      return Center(
        child: Text(
          type == 'live'
              ? 'No live auctions found'
              : type == 'upcoming'
              ? 'No upcoming auctions found'
              : 'No past auctions found',
          style: const TextStyle(
            fontSize: 14,
            color: Colors.grey,
          ),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 15,
      ),
      child: CommonCarouselSection(
        sectionTitle: '',
        auctions: auctions,
        isLoading: false,
        isVertical: true,
        isLive: type == 'live',
        isUpcoming: type == 'upcoming',
        showTime: type != 'past',
        onAuctionTap: (auction) {
          _openAuctionDetails(auction, type);
        },
      ),
    );
  }

  void _openAuctionDetails(dynamic auction, String type) {
    if (type == 'live') {
      NavigationService.push(
        LiveAuctions(
          auctionId: auction.id,
          banner: auction.auctionImage,
          endDate: auction.endDate,
          youtubeUrl: auction.streamURL,
          favouriteStatus: auction.isFavourite,
        ),
      );
    } else if (type == 'upcoming') {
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
    } else {
      NavigationService.push(
        UpcomingAuctionScreen(
          appBarTitle: 'Past Auctions',
          auctionId: auction.id,
          banner: auction.auctionImage,
          endDate: auction.endDate,
          youtubeUrl: auction.streamURL,
        ),
      );
    }
  }
}
