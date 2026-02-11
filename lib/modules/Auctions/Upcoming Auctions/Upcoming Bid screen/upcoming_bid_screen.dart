import 'package:flutter/material.dart';
import '../../../../core/constant/colors.dart';
import '../../../../core/widgets/custom_back_buttons.dart';

class UpcomingBidScreen extends StatefulWidget {
  const UpcomingBidScreen({super.key});

  @override
  State<UpcomingBidScreen> createState() => _UpcomingBidScreenState();
}

class _UpcomingBidScreenState extends State<UpcomingBidScreen> {
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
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
          title: const Text(
            "Upcoming Auctions - Bid",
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
            AllBidsView(),
            WinningBidsView(),
            LosingBidsView(),
          ],
        ),
      ),
    );
  }
}

class AllBidsView extends StatelessWidget {
  const AllBidsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text("Bidding will begin in 1 day 5 hours \nPlease check back once the bid goes live",
        style: TextStyle(fontSize: 14),),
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
