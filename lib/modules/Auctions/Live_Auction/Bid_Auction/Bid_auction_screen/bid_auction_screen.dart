import 'package:Galleria/core/utils/provider_ref.dart';
import 'package:Galleria/core/utils/run_after_build.dart';
import 'package:Galleria/core/widgets/custom_buttons.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../../core/common/custom_tab_bar.dart';
import '../../../../../core/common/dimensions.dart';
import '../../../../../core/common/navigation.dart';
import '../../../../../core/constant/colors.dart';
import '../../../../../core/services/navigation_service.dart';
import '../../../../../core/widgets/custom_appbar.dart';
import '../../../../../core/widgets/live_auction_itemcard.dart';
import '../../lot_screen/lot_detail_screen/lot_detail_screen.dart';
import '../../lot_screen/item_detail_screen/item_detail_screen.dart';
import '../model/user_bid_model.dart';
import '../provider/user_bid_provider.dart';

class BidAuctionScreen extends StatefulWidget {
  final String auctionId;
  const BidAuctionScreen({super.key, required this.auctionId});

  @override
  State<BidAuctionScreen> createState() => _BidAuctionScreenState();
}

class _BidAuctionScreenState extends State<BidAuctionScreen>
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

        provider.fetchUserBids(auctionId: widget.auctionId, type: type);
      }
    });
  }

  String typeByIndex(int index) {
    switch (index) {
      case 1:
        return "WIN";
      case 2:
        return "LOSE";
      default:
        return "All";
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
        appBar: const CustomAppBar(
          title: "Live Auctions - Bid",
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

                  if (list.isEmpty) {
                    return const Center(child: Text("No bids found"));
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
                          horizontal: 12,
                          vertical: 2,
                        ),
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
