import 'package:flutter/material.dart';

import '../../../core/constant/colors.dart';
import '../../../core/widgets/custom_back_buttons.dart';
import '../../../core/widgets/live_auction_itemcard.dart';

class PurchaseHistory extends StatefulWidget {
  const PurchaseHistory({super.key});

  @override
  State<PurchaseHistory> createState() => _PurchaseHistoryState();
}

class _PurchaseHistoryState extends State<PurchaseHistory> {

  final List<Map<String, String>> purchaseHistoryList = [
    {
      "image": "assets/images/ProductBanner.png",
      "title": "A 27-piece coffee service, The Seagull, Bing & Grøndahl, Denmark.",
      "lastbid": "Purchase Price",
      "amount": "500 INR",
    },
    {
      "image": "assets/images/ProductBanner.png",
      "title": "Vintage Ceramic Tea Set, Royal Copenhagen, Denmark.",
      "lastbid": "Purchase Price",
      "amount": "750 INR",
    },
    {
      "image": "assets/images/ProductBanner.png",
      "title": "A 27-piece coffee service, The Seagull, Bing & Grøndahl, Denmark.",
      "lastbid": "Purchase Price",
      "amount": "500 INR",
    },
    {
      "image": "assets/images/ProductBanner.png",
      "title": "Vintage Ceramic Tea Set, Royal Copenhagen, Denmark.",
      "lastbid": "Purchase Price",
      "amount": "750 INR",
    },
    {
      "image": "assets/images/ProductBanner.png",
      "title": "A 27-piece coffee service, The Seagull, Bing & Grøndahl, Denmark.",
      "lastbid": "Purchase Price",
      "amount": "500 INR",
    },
    {
      "image": "assets/images/ProductBanner.png",
      "title": "Vintage Ceramic Tea Set, Royal Copenhagen, Denmark.",
      "lastbid": "Purchase Price",
      "amount": "750 INR",
    },
    {
      "image": "assets/images/ProductBanner.png",
      "title": "A 27-piece coffee service, The Seagull, Bing & Grøndahl, Denmark.",
      "lastbid": "Purchase Price",
      "amount": "500 INR",
    },
    {
      "image": "assets/images/ProductBanner.png",
      "title": "Vintage Ceramic Tea Set, Royal Copenhagen, Denmark.",
      "lastbid": "Purchase Price",
      "amount": "750 INR",
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
          "Purchase History",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 12),
          child: Column(
            children: [
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: purchaseHistoryList.length,
                itemBuilder: (context, index) {
                  final item = purchaseHistoryList[index];

                  return PurchaseHisCard(
                    image: item["image"]!,
                    title: item["title"]!,
                    lastbid: item["lastbid"]!,
                    amount: item["amount"]!,
                  );
                  },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
