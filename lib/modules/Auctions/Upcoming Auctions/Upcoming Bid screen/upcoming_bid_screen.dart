import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/common/custom_tab_bar.dart';
import '../../../../core/common/dimensions.dart';
import '../../../../core/common/navigation.dart';
import '../../../../core/constant/colors.dart';
import '../../../../core/widgets/custom_back_buttons.dart';
import '../../../../core/widgets/live_auction_itemcard.dart';
import '../../Live_Auction/Bid_Auction/model/userBid_model.dart';
import '../../Live_Auction/Bid_Auction/provider/userBid_provider.dart';
import '../../Live_Auction/Lot_Screen/Lot_Detail_screen/lot_detail_screen.dart';
import '../../Live_Auction/Lot_Screen/item_detail_screen/item_detail_screen.dart';

class UpcomingBidScreen extends StatefulWidget {
  final String appBarTitle;
  final String auctionId;
  final String auctionTime;
  const UpcomingBidScreen({super.key,
  required this.appBarTitle,required this.auctionId,required this.auctionTime});

  @override
  State<UpcomingBidScreen> createState() => _UpcomingBidScreenState();
}

class _UpcomingBidScreenState extends State<UpcomingBidScreen>   with SingleTickerProviderStateMixin {

  late TabController _tabController;

  @override
  void initState() {
    super.initState();

    _tabController = TabController(length: 3, vsync: this);

    Future.microtask(() {
      context.read<UserBidsProvider>().fetchUserBids(
        auctionId: widget.auctionId,
        type: typeByIndex(_tabController.index),
      );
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
      case 1:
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
      appBar: AppBar(
        backgroundColor: appWhite,
        elevation: 0,
        scrolledUnderElevation: 0,
        leadingWidth: 44,
        leading: const Padding(
          padding: EdgeInsets.only(left: 8),
          child: CustomBackButtons(),
        ),
        title: Text(
          "${widget.appBarTitle} - Bid",
          style: TextStyle(fontSize: 18,fontWeight: FontWeight.w400,color: Colors.black),
        ),
        centerTitle: true,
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
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (provider.errorMessage != null) {
                    return Center(child: Text(provider.errorMessage!));
                  }

                  List<UserBid> list;

                  list = provider.bids;

                  if (list.isEmpty) {
                    return  Center(child: Text("Bidding will be in ${widget.auctionTime} Please check\nback once the bid goes live",));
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
                              changeScreen(
                                context,
                                ItemDetailScreen(
                                  productId: bid.productId!,
                                  auctionId: widget.auctionId,
                                  auctionTime: "",
                                ),
                              );
                            }
                            else if (bid.isLot && bid.lotId != null) {
                              changeScreen(
                                context,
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
        )
    );

  }
}

// class AllBidsView extends StatelessWidget {
//   const AllBidsView({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return Center(
//       child: Text("Bidding will begin in 1 day 5 hours \nPlease check back once the bid goes live",
//         style: TextStyle(fontSize: 14),),
//     );
//   }
// }
//
// class WinningBidsView extends StatelessWidget {
//   const WinningBidsView({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return Center(
//       child: Text("Winning Bids"),
//     );
//   }
// }
//
// class LosingBidsView extends StatelessWidget {
//   const LosingBidsView({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return Center(
//       child: Text("Losing Bids"),
//     );
//   }
// }
