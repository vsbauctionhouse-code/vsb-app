import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';

import '../../../../../core/common/dimensions.dart';
import '../../../../../core/common/navigation.dart';
import '../../../../../core/constant/app_assets.dart';
import '../../../../../core/constant/app_fonts.dart';
import '../../../../../core/constant/colors.dart';
import '../../../../../core/widgets/Filter_BottomSheet.dart';
import '../../../../../core/widgets/Place_BidRow.dart';
import '../../../../../core/widgets/carousal_custom_cards widget.dart';
import '../../../../../core/widgets/custom_back_buttons.dart';
import '../../../../../core/widgets/custom_rows.dart';
import '../item_detail_screen/item_detail_screen.dart';

class LotDetailScreen extends StatefulWidget {
  const LotDetailScreen({super.key});

  @override
  State<LotDetailScreen> createState() => _LotDetailScreenState();
}

class _LotDetailScreenState extends State<LotDetailScreen> {
  void openFilterBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return DraggableScrollableSheet(
          initialChildSize: 0.75,
          minChildSize: 0.5,
          maxChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: BidInstructionSheet(scrollController: scrollController),
            );
          },
        );
      },
    );
  }
  void openHistorySheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return DraggableScrollableSheet(
          initialChildSize: 0.55,
          minChildSize: 0.5,
          maxChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: BidHistorySheet(scrollController: scrollController),
            );
          },
        );
      },
    );
  }
  void contactInfoSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return DraggableScrollableSheet(
          initialChildSize: 0.50,
          minChildSize: 0.5,
          maxChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: ContactInfoSheet(scrollController: scrollController),
            );
          },
        );
      },
    );
  }
  void transportCostSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return DraggableScrollableSheet(
          initialChildSize: 0.50,
          minChildSize: 0.5,
          maxChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: TransportCostSheet(scrollController: scrollController),
            );
          },
        );
      },
    );
  }
  void purchaseInfoSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return DraggableScrollableSheet(
          initialChildSize: 0.60,
          minChildSize: 0.5,
          maxChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: PurchaseInfoSheet(scrollController: scrollController),
            );
          },
        );
      },
    );
  }

  final TextEditingController bidController = TextEditingController();

  final String lotDescriptionHtml = """
<p><b>Wear due to age and use.</b></p>

<p>
14K gold, lever escapement, circa 1907. Weight 155 g.<br>
Case no. 93154, Movement no. 15658278.
</p>

<ul>
  <li>The movement is running at the time of cataloguing</li>
  <li>No guarantee of future function</li>
  <li>Movement not tested for timekeeping accuracy</li>
  <li>May require servicing at buyer’s expense</li>
  <li>No warranty of water resistance</li>
</ul>

<p>
Potential buyers should inspect each watch to satisfy themselves as to condition.
</p>
""";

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
          "Lot Details",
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
          padding: const EdgeInsets.symmetric(vertical: 4.0,horizontal: 8),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Lot name",
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600,),),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      "Follow",
                      style: TextStyle(color: Colors.white,fontSize: 14),
                    ),
                  )
                ],
              ),
              const HeightGap(gap: 0.020),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: EdgeInsets.zero,
                  itemCount: 4, // number of categories
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 10,
                    mainAxisExtent: 155
                  ),
                  itemBuilder: (context, index) {
                    return LotDetailCard(
                      image: AppAssets.fruitBasket,
                      title: "A 27-piece coffee service,The Seagull, Bing & Grøndahl, Denmark.",
                      label: "Estimate Bid",
                      onTap: () {
                        changeScreen(context, const ItemDetailScreen());
                      },
                    );
                  },
                ),
              ),
              const HeightGap(gap: 0.020),
              PriceRowContainer(
                label: "Auction Closes",
                amount: "Dec 23, 11:45 PM IST",
              ),
              const HeightGap(gap: 0.010),
              PriceRowContainer(
                label: "Reserved Price",
                amount: "2,650 INR",
              ),
              const HeightGap(gap: 0.010),
              PriceRowContainer(
                label: "Current Bid",
                amount: "2,650 INR",
              ),
              const HeightGap(gap: 0.010),
              PriceRowContainer(
                label: "Estimate",
                amount: "10,000 INR",
              ),
              Html(
                data: lotDescriptionHtml,
                style: {
                  "p": Style(
                    fontSize: FontSize(13),fontFamily: AppFonts.timesNewRoman,
                    lineHeight: LineHeight.number(1.5),
                    color: Colors.black87,
                  ),
                  "li": Style(
                    fontSize: FontSize(13),fontFamily: AppFonts.timesNewRoman,
                    padding: HtmlPaddings.only(left: 6),
                  ),
                  "b": Style(
                    fontWeight: FontWeight.w700,fontFamily: AppFonts.timesNewRoman,
                    color: Colors.black,
                  ),
                },
              ),
              const HeightGap(gap: 0.0010),
              InfoRowContainer(label: "What will the transport cost?",onTap: (){
                transportCostSheet(context);
              },),
              const HeightGap(gap: 0.010),
              InfoRowContainer(label: "Purchasing info",onTap: (){
                purchaseInfoSheet(context);
              },),
              const HeightGap(gap: 0.010),
              InfoRowContainer(label: "Contact Info",onTap: (){
                contactInfoSheet(context);
              },),
              const HeightGap(gap: 0.010),
              InfoRowContainer(label: "Check Bid History (8)",onTap: (){
                openHistorySheet(context);
              },),

              const HeightGap(gap: 0.020),
              InfoCard(),
              const HeightGap(gap: 0.020),
              PlaceBidRow(
                controller: bidController,
                onPlaceBid: () {
                  openFilterBottomSheet(context);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
