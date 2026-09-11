import 'package:Galleria/core/utils/run_after_build.dart';
import 'package:Galleria/core/widgets/custom_appbar.dart';
import 'package:Galleria/core/widgets/custom_buttons.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/common/custom_tab_bar.dart';
import '../../../core/common/dimensions.dart';
import '../../../core/common/navigation.dart';
import '../../../core/constant/colors.dart';
import '../../../core/services/navigation_service.dart';
import '../../../core/utils/provider_ref.dart';
import '../../../core/widgets/live_auction_itemcard.dart';
import '../../auctions/live_auction/bid_auction/model/user_bid_model.dart';
import '../../auctions/live_auction/bid_auction/provider/user_bid_provider.dart';
import '../../auctions/live_auction/lot_screen/lot_detail_screen/lot_detail_screen.dart';
import '../../auctions/live_auction/lot_screen/item_detail_screen/item_detail_screen.dart';

class BiddingScreen extends StatefulWidget {
  const BiddingScreen({super.key,this.isTab=false});
  final bool isTab;

  @override
  State<BiddingScreen> createState() => _BiddingScreenState();
}

class _BiddingScreenState extends State<BiddingScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();

    _tabController = TabController(length: 3, vsync: this);

    runAfterBuild(()async{
      final provider = userBidsProvider();

      await provider.fetchAuctionIds();

      if (provider.auctionIds.isNotEmpty) {
        await provider.fetchUserBidsForAllAuctions(
          auctionIds: provider.auctionIds,type: typeByIndex(_tabController.index),
        );
      }
    });

    // WidgetsBinding.instance.addPostFrameCallback((_) async {
    //   final provider = context.read<UserBidsProvider>();
    //   await provider.fetchAuctionIds();
    //
    //   if (provider.auctionIds.isNotEmpty) {
    //
    //     await provider.fetchUserBidsForAllAuctions(
    //       auctionIds: provider.auctionIds,type: typeByIndex(_tabController.index),
    //     );
    //   }
    // });

    _tabController.addListener(() {

      if (!_tabController.indexIsChanging) {

        final provider = context.read<UserBidsProvider>();
        if (provider.auctionIds.isEmpty) return;

        String type = "All";
        if (_tabController.index == 1) {
          type = "WIN";
        } else if (_tabController.index == 2) {
          type = "LOSS";
        }

        provider.fetchUserBidsForAllAuctions(auctionIds: provider.auctionIds,type: type);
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
      appBar: CustomAppBar(
          title: "Bidding",
          onBack: () {
            if(widget.isTab){
              bottomTabsProvider().currentIndex = 0;
            }else{
              NavigationService.pop();
            }
          }
      ),

        body:Column(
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

                  list = provider.bids;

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
                        padding: const EdgeInsets.symmetric(horizontal: 12,vertical: 2),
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
                              changeScreen(
                                context,
                                ItemDetailScreen(
                                  productId: bid.productId!,
                                  auctionId: provider.auctionIds.first,
                                  auctionTime: "",
                                ),
                              );
                            }
                            else if (bid.isLot && bid.lotId != null) {
                              changeScreen(
                                context,
                                LotDetailScreen(
                                  lotId: bid.lotId!,
                                  auctionId: provider.auctionIds.first,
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
        )
    );
  }
}