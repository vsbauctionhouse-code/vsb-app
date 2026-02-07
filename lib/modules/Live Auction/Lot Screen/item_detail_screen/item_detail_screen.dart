import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';

import '../../../../core/widgets/Filter_BottomSheet.dart';
import '../../../../core/widgets/Place_BidRow.dart';
import '../../../../core/widgets/carousal_custom_containers widget.dart';
import '../../../../core/constant/colors.dart';
import '../../../../core/widgets/custom_back_buttons.dart';
import '../../../../core/widgets/custom_rows.dart';

class ItemDetailScreen extends StatefulWidget {
  const ItemDetailScreen({super.key});

  @override
  State<ItemDetailScreen> createState() => _ItemDetailScreenState();
}

class _ItemDetailScreenState extends State<ItemDetailScreen> {

  int selectedIndex = 0;

  final List<String> images = [
    "assets/images/clock.png",
    "assets/images/clock1.png",
    "assets/images/clock2.png",
    "assets/images/clock3.png",
    "assets/images/clock.png",
    "assets/images/clock1.png",
    "assets/images/clock2.png",
  ];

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
      backgroundColor: appBackground,
      appBar: AppBar(
        backgroundColor: appBackground,
        elevation: 0,
        scrolledUnderElevation: 0,
        leadingWidth: 44,
        leading: Padding(
          padding: const EdgeInsets.only(left: 8),
          child: CustomBackButtons(),
        ),

        title: const Text(
          "Item Details",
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
              SizedBox(
                height: 200,
                child: Row(
                  children: [
                    /// MAIN IMAGE
                    Expanded(
                      child: Column(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.asset(
                              images[selectedIndex],
                              height: 180,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          ),

                          const SizedBox(height: 8),

                          /// DOT INDICATOR
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(
                              images.length,
                                  (index) => Container(
                                margin: const EdgeInsets.symmetric(horizontal: 3),
                                height: 6,
                                width: selectedIndex == index ? 18 : 6,
                                decoration: BoxDecoration(
                                  color: selectedIndex == index
                                      ? Colors.black
                                      : Colors.grey.shade400,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 8),

                    /// RIGHT SIDE THUMBNAILS
                    SizedBox(
                      width: 50,
                      child: ListView.builder(
                        itemCount: images.length > 4 ? 4 : images.length,
                        itemBuilder: (context, index) {
                          final bool isLast =
                              index == 3 && images.length > 4;

                          return GestureDetector(
                            onTap: () {
                              if (!isLast) {
                                setState(() => selectedIndex = index);
                              }
                            },
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.asset(
                                      images[index],
                                      height: 40,
                                      width: 40,
                                      fit: BoxFit.cover,
                                    ),
                                  ),

                                  /// +5 OVERLAY
                                  if (isLast)
                                    Container(
                                      height: 40,
                                      width: 40,
                                      decoration: BoxDecoration(
                                        color: Colors.black.withOpacity(0.6),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Center(
                                        child: Text(
                                          "+${images.length - 4}",
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      "Waltham, pocket watch,\n hunter, 56.5 mm.",
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),

                  const SizedBox(width: 10),

                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      "Follow",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20),
              PriceRowContainer(
                label: "Auction Closes",
                amount: "Dec 23, 11:45 PM IST",
              ),
              SizedBox(height: 10),
              PriceRowContainer(
                label: "Reserved Price",
                amount: "2,650 INR",
              ),
              SizedBox(height: 10),
              PriceRowContainer(
                label: "Estimate",
                amount: "10,000 INR",
              ),
              Html(
                data: lotDescriptionHtml,
                style: {
                  "p": Style(
                    fontSize: FontSize(12),
                    lineHeight: LineHeight.number(1.5),
                    color: Colors.black87,
                  ),
                  "li": Style(
                    fontSize: FontSize(12),
                    padding: HtmlPaddings.only(left: 6),
                  ),
                  "b": Style(
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                  ),
                },
              ),
              InfoRowContainer(label: "What will the transport cost?",onTap: (){},),
              SizedBox(height: 10),
              InfoRowContainer(label: "Purchasing info",onTap: (){},),
              SizedBox(height: 10),
              InfoRowContainer(label: "Contact Info",onTap: (){},),
              SizedBox(height: 10),
              InfoRowContainer(label: "Check Bid History (16)",onTap: (){},),
              SizedBox(height: 20),
              InfoCard(),
              SizedBox(height: 10),
              PriceRowContainer(
                label: "Current Bid",
                amount: "2,650 INR",
              ),
              SizedBox(height: 10),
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
