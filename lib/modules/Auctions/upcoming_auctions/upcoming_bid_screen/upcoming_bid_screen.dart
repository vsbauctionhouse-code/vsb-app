import 'package:Galleria/core/utils/provider_ref.dart';
import 'package:Galleria/core/utils/run_after_build.dart';
import 'package:Galleria/core/widgets/custom_buttons.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/common/custom_tab_bar.dart';
import '../../../../core/common/dimensions.dart';
import '../../../../core/common/navigation.dart';
import '../../../../core/constant/colors.dart';
import '../../../../core/services/navigation_service.dart';
import '../../../../core/widgets/custom_appbar.dart';
import '../../../../core/widgets/live_auction_itemcard.dart';
import '../../live_auction/bid_auction/model/user_bid_model.dart';
import '../../live_auction/bid_auction/provider/user_bid_provider.dart';
import '../../live_auction/lot_screen/lot_detail_screen/lot_detail_screen.dart';
import '../../live_auction/lot_screen/item_detail_screen/item_detail_screen.dart';

class UpcomingBidScreen extends StatefulWidget {
  final String appBarTitle;
  final String auctionId;
  final String auctionTime;
  final String startTime;
  final bool isPastAuction;
  const UpcomingBidScreen(
      {super.key,
      required this.appBarTitle,
      required this.auctionId,
      required this.auctionTime,
      required this.startTime,
      this.isPastAuction = false});

  @override
  State<UpcomingBidScreen> createState() => _UpcomingBidScreenState();
}

class _UpcomingBidScreenState extends State<UpcomingBidScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();

    _tabController = TabController(length: 3, vsync: this);

    runAfterBuild(() async {
      await userBidsProvider().fetchUserBids(
          auctionId: widget.auctionId, type: typeByIndex(_tabController.index));
    });

    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        final provider = context.read<UserBidsProvider>();

        String type = "All";

        if (_tabController.index == 1) {
          type = "WIN";
        } else if (_tabController.index == 2) {
          type = "LOSS";
        }

        provider.fetchUserBids(
          auctionId: widget.auctionId,
          type: type,
        );
      }
    });
  }

  String typeByIndex(int index) {
    switch (index) {
      case 0:
        return "All";
      case 2:
        return "LOSE";
      default:
        return "WIN";
    }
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
          title: "${widget.appBarTitle} - Bid",
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const HeightGap(gap: 0.01),
            CustomTabBar(
              controller: _tabController,
              tabs: const ["All", "Winning", "Losing"],
              onTabTap: (index) {
                setState(() {});
              },
            ),
            Expanded(
              child: Consumer<UserBidsProvider>(
                builder: (context, provider, _) {
                  if (provider.isLoading) {
                    return const Center(child: CustomProgressIndicator());
                  }

                  if (provider.errorMessage != null) {
                    return Center(child: Text(provider.errorMessage!));
                  }

                  List<UserBid> list;

                  list = provider.bids.cast<UserBid>();
                  if (list.isEmpty ||
                      widget.appBarTitle == 'Upcoming Auctions') {
                    return Center(
                        child: Text(
                      textAlign: TextAlign.center,
                      widget.isPastAuction
                          ? 'No past data auction found'
                          : "Bidding will be in ${widget.startTime}.\nPlease check back once the bid goes live",
                    ));
                  }

                  return ListView.builder(
                    itemCount: list.length,
                    padding: const EdgeInsets.only(top: 15, bottom: 15),
                    itemBuilder: (_, i) {
                      final bid = list[i];
                      if ((bid.highestBid) == 0 && (bid.yourBid) == 0) {
                        return const SizedBox();
                      }

                      return Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 2),
                        child: BidItemCard(
                          image: bid.image,
                          title: bid.name,
                          lastbid: "last Bid",
                          amount: "${bid.highestBid} INR",
                          yourbid: "Your Bid",
                          bidAmount: "${bid.yourBid} INR",
                          buttonText: "Bid Now",
                          status: bid.status,
                          onButtonTap: () {
                            if (bid.isProduct && bid.productId != null) {
                              NavigationService.push(
                                ItemDetailScreen(
                                  productId: bid.productId!,
                                  auctionId: widget.auctionId,
                                  auctionTime: "",
                                ),
                              );
                            } else if (bid.isLot && bid.lotId != null) {
                              NavigationService.push(
                                LotDetailScreen(
                                  lotId: bid.lotId!,
                                  auctionId: widget.auctionId,
                                  auctionTime: "",
                                ),
                              );
                            }
                          },
                          onFavouriteTap: () {},
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ));
  }
}
