import 'package:flutter/material.dart';

import '../../../../core/constant/colors.dart';
import '../../../../core/widgets/custom_back_buttons.dart';
import '../../Live Auction/follow Auction screen/follow_auction_screen.dart';

class UpcomingFollow extends StatefulWidget {
  const UpcomingFollow({super.key});

  @override
  State<UpcomingFollow> createState() => _UpcomingFollowState();
}

class _UpcomingFollowState extends State<UpcomingFollow> {
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: appWhite,
        appBar: AppBar(
          backgroundColor: appWhite,
          elevation: 0,
          scrolledUnderElevation: 0,

          leadingWidth: 44,

          leading: Padding(
            padding: const EdgeInsets.only(left: 8),
            child: CustomBackButtons(),
          ),

          title: const Text(
            "Upcoming Auctions - Followed",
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
                  Tab(text: "Followed Sku's"),
                  Tab(text: "Followed Lot's"),
                ],
              ),
            ),
          ),
        ),
        body: const TabBarView(
          physics: BouncingScrollPhysics(),
          children: [
            FollowSku(),
            FollowSku(),
          ],
        ),
      ),
    );
  }
}
