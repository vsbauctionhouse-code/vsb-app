import 'package:flutter/material.dart';

import '../../../../core/constant/colors.dart';
import '../../../../core/widgets/custom_back_buttons.dart';
import '../Bid_All_screen/all_Bid_screen.dart';

class BidAuctionScreen extends StatefulWidget {
  const BidAuctionScreen({super.key});

  @override
  State<BidAuctionScreen> createState() => _BidAuctionScreenState();
}

class _BidAuctionScreenState extends State<BidAuctionScreen> {
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: appBackground,
        appBar: AppBar(
          backgroundColor: appBackground,
          elevation: 0,
          scrolledUnderElevation: 0,
          leadingWidth: 44,
          leading: const Padding(
            padding: EdgeInsets.only(left: 8),
            child: CustomBackButtons(),
          ),
          title: const Text(
            "Live Auctions - Bid",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
          centerTitle: true,

          bottom:PreferredSize(
            preferredSize: const Size.fromHeight(48),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: Colors.white,
              ),
              child: TabBar(
                indicator: const UnderlineTabIndicator(
                  borderSide: BorderSide(
                    width: 2.5,
                    color: Colors.black,
                  ),
                ),

                indicatorSize: TabBarIndicatorSize.tab,
                labelColor: Colors.black,
                unselectedLabelColor: Colors.grey,
                labelStyle: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
                tabs: const [
                  Tab(text: "All"),
                  Tab(text: "Winning"),
                  Tab(text: "Losing"),
                ],
              ),
            ),
          ),
        ),

        body: const TabBarView(
          physics: BouncingScrollPhysics(),
          children: [
            AllBidScreen(),
            WinningBidsView(),
            LosingBidsView(),
          ],
        ),
      ),
    );
  }
}


class WinningBidsView extends StatelessWidget {
  const WinningBidsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text("Winning Bids"),
    );
  }
}

class LosingBidsView extends StatelessWidget {
  const LosingBidsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text("Losing Bids"),
    );
  }
}
