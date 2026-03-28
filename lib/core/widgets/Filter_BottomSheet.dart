import 'package:Galleria/core/constant/app_assets.dart';
import 'package:Galleria/core/constant/app_fonts.dart';
import 'package:Galleria/core/widgets/shimmer_effects.dart';
import 'package:Galleria/modules/Auctions/deposit/provider/deposit_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import '../../modules/Auctions/provider/auction_provider.dart';
import '../../modules/Category/category_product.dart';
import '../../modules/Category/provider/category_provider.dart';
import '../../modules/Profile/CMS/provider/cms_provider.dart';
import '../../modules/home/filter_result/page/filter_result.dart';
import '../../modules/sell_with_us/model/category_model.dart';
import '../../modules/sell_with_us/provider/sellWithUs_Provider.dart';
import '../common/dimensions.dart';
import '../common/navigation.dart';
import '../constant/colors.dart';
import 'Place_BidRow.dart';
import 'custom_buttons.dart';
import 'custom_rows.dart';

class FilterBottomSheet extends StatefulWidget {
  final ScrollController scrollController;
  final bool isLiveAuction;
  final String? auctionId;

  const FilterBottomSheet({super.key, required this.scrollController,
    this.isLiveAuction = false,this.auctionId,});

  @override
  State<FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<FilterBottomSheet> {

  String? selectedCategoryId;
  String? selectedCategory;
  String selectedPricing = "Low to High";
  String selectedSort = "All";
  // List<String> selectedStatus = [];
  List<String> selectedType = [];
  RangeValues priceRange = const RangeValues(1000, 20000);
  DateTime? selectedDate;

  final categories = ["Category A", "Category B", "Category C"];
  final pricing = ["Low to High", "High to Low"];
  final sort = ["Ending Soonest","Newly Listed",]; // "Highest Bids"
  final auctionType = ["Live", "Upcoming", "Past","BuyNow"];
  // final auctionType = ["All","Timed Auction", "Reserved Auction", "No-Reserved Auction"];

  List<String> getSelectedTypes() {
    return selectedType.map((type) {
      switch (type) {
        case "LIVE":
          return "LIVE";
        case "UPCOMING":
          return "UPCOMING";
        case "PAST":
          return "PAST";
        case "BUYNOW":
          return "BUYNOW";
        default:
          return type.toUpperCase();
      }
    }).toList();
  }

  int getSortValue() {
    return selectedPricing == "Low to High" ? 1 : -1;
  }

  String? getSortBy() {
    switch (selectedSort) {
      case "Ending Soonest":
        return "END-SOON";
      case "Newly Listed":
        return "NEW-LISTED";
      default:
        return null;
    }
  }

  String? getStartDate() {
    if (selectedDate == null) return null;

    return selectedDate!
        .toUtc() // ✅ convert to UTC
        .toIso8601String(); // ✅ ISO format
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<SellWithUsProvider>(context, listen: false).fetchSellCategories();
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        controller: widget.scrollController,
        child: Padding(
          padding: EdgeInsets.only(left: 12,right: 12,top: 12,
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade400,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),

              const Text("Filter",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),

              const HeightGap(gap: 0.030),
              sectionTitle("Sort By Category"),

              Consumer<SellWithUsProvider>(
                  builder: (context, provider, child) {
                    if (provider.isLoading) {
                      return buildCategoryShimmer();
                    }

                    List<CategoryModel> categories = provider.categoryList;

                    return Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: categories.map((cat) {
                        return customChoiceChip(
                          label: cat.categoryName, // use name
                          isSelected: selectedCategoryId == cat.id,
                          onTap: () {
                            setState(() {
                              selectedCategory = cat.categoryName;
                              selectedCategoryId = cat.id;
                            });
                          },
                        );
                      }).toList(),
                    );
                  }),

              const HeightGap(gap: 0.030),

              sectionTitle("By Pricing"),

              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: pricing.map((pri) {
                  return customChoiceChip(
                    label: pri,
                    isSelected: selectedPricing == pri,
                    onTap: () => setState(() => selectedPricing = pri),
                  );
                }).toList(),
              ),

              const HeightGap(gap: 0.030),

              if (!widget.isLiveAuction) ...[
                sectionTitle("Sort By"),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: sort.map((sort) {
                    return customChoiceChip(
                      label: sort,
                      isSelected: selectedSort == sort,
                      onTap: () => setState(() => selectedSort = sort),
                    );
                  }).toList(),
                ),
                const HeightGap(gap: 0.030),
              ],

              if (!widget.isLiveAuction) ...[
                sectionTitle("Auction Type"),

                Wrap(
                  spacing: 8, runSpacing: 8,
                  children: auctionType.map((status) {
                    final isSelected = selectedType.contains(status);
                    return customChoiceChip(
                      label: status,
                      isSelected: isSelected,
                      onTap: () {
                        setState(() {
                          isSelected
                              ? selectedType.remove(status)
                              : selectedType.add(status);
                        });
                        },
                    );
                  }).toList(),
                ),
                const HeightGap(gap: 0.030),
              ],
              // sectionTitle("Auction Type"),
              //
              // Wrap(
              //   spacing: 8,
              //   runSpacing: 8,
              //   children: auctionType.map((type) {
              //     final isSelected = selectedType.contains(type);
              //     return customChoiceChip(
              //       label: type,
              //       isSelected: isSelected,
              //       onTap: () {
              //         setState(() {
              //           isSelected
              //               ? selectedType.remove(type)
              //               : selectedType.add(type);
              //         });
              //       },
              //     );
              //   }).toList(),
              // ),
              // const HeightGap(gap: 0.030),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  sectionTitle("Price Range"),
                  Row(
                    children: [
                      Text("${priceRange.start.toInt()}INR - ",
                          style: const TextStyle(fontSize: 12)),
                      Text("${priceRange.end.toInt()}INR",
                          style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                ],
              ),

              RangeSlider(
                values: priceRange,
                min: 1000,
                max: 20000,
                divisions: 100,
                activeColor: Colors.black,
                inactiveColor: Colors.grey.shade300,
                labels: RangeLabels(
                  "${priceRange.start.toInt()}INR",
                  "${priceRange.end.toInt()}INR",
                ),
                onChanged: (values) {
                  setState(() => priceRange = values);
                },
              ),


              const HeightGap(gap: 0.010),

              if (!widget.isLiveAuction) ...[
                sectionTitle("Date Filter"),

                InkWell(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2030),
                    );
                  if (picked != null) {
                    setState(() => selectedDate = picked);
                  }
                },
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        selectedDate == null
                            ? "Select Date"
                            : "${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}",
                      ),
                    ],
                  ),
                ),
              ),

                const HeightGap(gap: 0.020),
              ],

              /// Buttons
              Row(
                children: [
                  Expanded(
                    child:  AppButton(
                      height: 40,
                      backgroundColor: greyColor,
                      text: "Clear All or close",
                      fontSize: 14,fontWeight: FontWeight.w700,
                      onTap: () {
                        Navigator.pop(context);
                        setState(() {
                          selectedCategory = "Category A";
                          selectedPricing = "Low to High";
                          selectedSort = "All";
                          selectedType.clear();
                          priceRange = const RangeValues(100, 1000);
                          selectedDate = null;
                        });
                      },
                    ),

                  ),
                  const SizedBox(width: 12),

                  Expanded(
                    child:  AppButton(
                      height: 40,
                      backgroundColor: themeBlack,
                      text: "Apply",
                      fontSize: 14,fontWeight: FontWeight.w700,
                        onTap: () {
                        final filterData = {
                          "categoryId": selectedCategoryId != null ? [selectedCategoryId] : [],
                          "minPrice": priceRange.start.toInt(),
                          "maxPrice": priceRange.end.toInt(),
                          "sort": getSortValue(),

                          /// ✅ Add auctionId only for LiveAuction
                          if (widget.isLiveAuction && widget.auctionId != null)
                            "auctionId": widget.auctionId,

                          /// ❌ Skip these for LiveAuction
                          if (!widget.isLiveAuction) ...{
                            "type": getSelectedTypes(),
                            if (getSortBy() != null) "sortBy": getSortBy(),
                            if (getStartDate() != null) "startDate": getStartDate(),
                          }
                        };

                        debugPrint("FINAL FILTER BODY -> $filterData");

                        /// ✅ SAME NAVIGATION FOR BOTH
                        changeScreen(
                          context,
                          FilterResult(filters: filterData,isLiveAuction: widget.isLiveAuction, ),
                        );
                      }
                        // onTap: () {
                        //
                        //   final filterData = {
                        //     "categoryId": selectedCategoryId != null ? [selectedCategoryId] : [],
                        //     "type": getSelectedTypes(),
                        //     "minPrice": priceRange.start.toInt(),
                        //     "maxPrice": priceRange.end.toInt(),
                        //     "sort": getSortValue(),
                        //     if (getSortBy() != null) "sortBy": getSortBy(),
                        //     if (getStartDate() != null) "startDate": getStartDate(),
                        //   };
                        //
                        //   /// PRINT FILTER DATA
                        //   debugPrint("--------- FILTER DATA ---------");
                        //   debugPrint("CategoryId: ${filterData["categoryId"]}");
                        //   debugPrint("Type: ${filterData["type"]}");
                        //   debugPrint("Min Price: ${filterData["minPrice"]}");
                        //   debugPrint("Max Price: ${filterData["maxPrice"]}");
                        //   debugPrint("Sort: ${filterData["sort"]}");
                        //   debugPrint("SortBy: ${filterData["sortBy"]}");
                        //   debugPrint("Start Date: ${filterData["startDate"]}");
                        //   debugPrint("--------------------------------");
                        //
                        //   /// PRINT FULL MAP
                        //   debugPrint("Full Filter Map -> $filterData");
                        //
                        //   changeScreen(
                        //     context,
                        //     FilterResult(filters: filterData),
                        //   );
                        // }
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  }
  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: Colors.black,
        ),
      ),
    );
  }


Widget customChoiceChip({
  required String label,
  required bool isSelected,
  required VoidCallback onTap,
}) {
  return InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(20),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: isSelected ? Colors.black : themegrey,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: isSelected ? Colors.white : Colors.black,
        ),
      ),
    ),
  );}



class BidInstructionSheet extends StatefulWidget {
  final ScrollController scrollController;

  const BidInstructionSheet({super.key, required this.scrollController});

  @override
  State<BidInstructionSheet> createState() => _BidInstructionSheet();
}
class _BidInstructionSheet extends State<BidInstructionSheet> {

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DepositProvider>().fetchDepositDetails(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<DepositProvider>(
        builder: (context, provider, _) {
          final amount = provider.depositAmount;
          return SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              controller: widget.scrollController,
              child: Padding(
                padding: EdgeInsets.only(left: 10, right: 10, top: 2, bottom: 0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        margin: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade400,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),

                    Center(child: Image.asset(AppAssets.lock, height: 80, width: 80)),
                    const HeightGap(gap: 0.010),
                    Center(
                      child: Text("Security Deposit Required",
                        style: TextStyle(fontSize: 18,
                            fontWeight: FontWeight.w700,fontFamily: AppFonts.timesNewRoman),
                      ),
                    ),

                    const HeightGap(gap: 0.010),
                    sectionTitle("To start bidding, a refundable security deposit is required. This helps maintain a safe and trusted bidding environment."),
                    Container(
                      color: Colors.black,
                      width: double.infinity,
                      child: Padding(
                        padding: const EdgeInsets.all(4.0),
                        child: Column(
                          children: [
                            Center(
                              child: provider.isLoading
                                  ? const CircularProgressIndicator(
                                  color: Colors.white)
                                  : Text("INR ${amount.toDouble().toStringAsFixed(2)} (Refundable)",
                                style: const TextStyle(
                                  fontSize: 18,fontWeight: FontWeight.w700,color: appWhite,),
                              ),
                            ),
                            bullet("This amount will be locked as a safety deposit",
                                textColor: appWhite),
                            bullet("You can bid freely after payment",
                                textColor: appWhite),
                            bullet("No charges will be deducted unless policy is violated",
                                textColor: appWhite),
                          ],
                        ),
                      ),
                    ),
                    const HeightGap(gap: 0.010),
                    const Text("Refund Assurance",
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                    ),
                    bullet("This amount will be locked as a safety deposit"),
                    bullet("You can bid freely after payment"),
                    bullet("No charges will be deducted unless policy is violated"),
                    const HeightGap(gap: 0.010),
                    const Text("Refunds are processed within 5–10 business days after account closure.",
                      style: TextStyle(fontSize: 12,
                        fontWeight: FontWeight.w500,fontStyle: FontStyle.italic,),
                    ),
                    const HeightGap(gap: 0.010),
                    const Text("Why This Deposit?",
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                    ),
                    const HeightGap(gap: 0.010),
                    bullet("This amount will be locked as a safety deposit"),
                    bullet("You can bid freely after payment"),
                    bullet("No charges will be deducted unless policy is violated"),
                    const HeightGap(gap: 0.010),
                    Center(
                      child: const Text(
                        "By continuing, you agree to our Security Deposit Policy \nand Terms & Conditions",
                        style: TextStyle(fontSize: 12,fontWeight: FontWeight.w500,fontStyle: FontStyle.italic),
                      ),
                    ),
                    const HeightGap(gap: 0.040),
                    PayNowRow(
                      amount: amount,
                    ),
                  ],
                ),
              ),
            ),
          );
        });
  }

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style:  TextStyle(
          fontSize: 13,
          fontFamily: AppFonts.timesNewRoman,fontWeight: FontWeight.w500,color: Colors.black),
      ),
    );
  }
}



class BidHistorySheet extends StatefulWidget {
  final String auctionId;
  final String? productId;
  final String? lotId;
  final ScrollController scrollController;
  final String auctionTime;
  final bool? isPastAuction;

  const BidHistorySheet({super.key, required this.scrollController,
    required this.auctionId,
    this.productId,
    this.lotId,required this.auctionTime,this.isPastAuction,
  });

  @override
  State<BidHistorySheet> createState() => _BidHistorySheet();
}
class _BidHistorySheet extends State<BidHistorySheet> {

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuctionProvider>().fetchBidHistory(
        auctionId: widget.auctionId,
        productId: widget.productId,
        lotId: widget.lotId,
      );
    });
  }
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Consumer<AuctionProvider>(
          builder: (context, provider, _) {
            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              controller: widget.scrollController,
              child: Padding(
                padding: EdgeInsets.only(
                  left: 12,right: 12,top: 2,
                  bottom: MediaQuery.of(context).viewInsets.bottom + 16,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        margin: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade400,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),

                    Text(
                      "Bid History (${provider.history.length})",
                      style: TextStyle(fontSize: 16,
                          fontWeight: FontWeight.w700,fontFamily: AppFonts.timesNewRoman),
                    ),

                    const SizedBox(height: 10),

                    if (provider.isLoading)
                      buildBidHistoryShimmer(),

                    if (provider.error != null)
                      Center(child: Text(provider.error!)),

                    if (!provider.isLoading && provider.history.isEmpty)
                      Center(
                        child: Text(
                          (widget.isPastAuction ?? false)
                              ? "No bidding activity found for this auction."
                              : "Bidding will begin in ${widget.auctionTime}.\nPlease check back once the bid goes live.",
                          textAlign: TextAlign.center,style: TextStyle( fontSize: 14,fontWeight: FontWeight.w600,color: Colors.black54),
                        ),
                      ),

                    /// list
                    if (provider.history.isNotEmpty)
                      ...provider.history.asMap().entries.map((entry) {

                        final index = entry.key;
                        final bid = entry.value;

                        final date = DateTime.tryParse(bid.addedDate)?.toLocal();

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 20),
                          child: HistoryRowContainer(
                            circleText: "${index + 1}",
                            label: "Bid by ${bid.userName}",
                            amount: "${bid.bidAmount} INR",
                            bottomRightText: date != null
                                ? "${date.day}-${date.month}-${date.year} "
                                "${date.hour.toString().padLeft(2, '0')}:"
                                "${date.minute.toString().padLeft(2, '0')}"
                                : "",
                            circleColor: themeBlack,
                          ),
                        );
                      }),
                  ],
                ),
              ),
            );
          },
      ),
    );
  }
}


class ContactInfoSheet extends StatefulWidget {
  final ScrollController scrollController;

  const ContactInfoSheet({super.key, required this.scrollController});

  @override
  State<ContactInfoSheet> createState() => _ContactInfoSheet();
}
class _ContactInfoSheet extends State<ContactInfoSheet> {

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CMSProvider>().fetchListingDetail();
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        controller: widget.scrollController,
        child: Padding(
          padding: EdgeInsets.only(
            left: 12,right: 12,top: 2,
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade400,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),

              Consumer<CMSProvider>(
                builder: (context, provider, _) {

                  if (provider.isLoading) {
                    return buildContactInfoShimmer();
                  }

                  return Html(
                    data: provider.listingDetail?.contactInfo ?? "",
                  );
                },
              ),

              const HeightGap(gap: 0.030),
            ],
          ),
        ),
      ),
    );
  }
}



class TransportCostSheet extends StatefulWidget {
  final ScrollController scrollController;

  const TransportCostSheet({super.key, required this.scrollController});

  @override
  State<TransportCostSheet> createState() => _TransportCostSheet();
}
class _TransportCostSheet extends State<TransportCostSheet> {

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CMSProvider>().fetchListingDetail();
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        controller: widget.scrollController,
        child: Padding(
          padding: EdgeInsets.only(
            left: 12,right: 12,top: 2,
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade400,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),

              Consumer<CMSProvider>(
                builder: (context, provider, _) {
                  return Html(
                    data: provider.listingDetail?.transportCost ?? "",
                  );
                },
              ),

              //  Text("What will the transport details?",
              //   style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600,fontFamily: AppFonts.timesNewRoman),
              // ),
              //
              // const HeightGap(gap: 0.020),
              //
              // RichText(
              //   text: TextSpan(
              //     style:  TextStyle(
              //       fontSize: 13,
              //       fontWeight: FontWeight.w400,fontFamily: AppFonts.timesNewRoman,color: Colors.black),
              //     children: [
              //       const TextSpan(
              //         text: "Packaging and insurance\n\n",
              //         style: TextStyle(fontWeight: FontWeight.w600,fontSize: 14),
              //       ),
              //       const TextSpan(
              //         text: "All items sent from Bukowskis are fully insured and carefully inserted in discreet packaging to protect your unique item.\n\n",
              //       style: TextStyle(fontSize: 14)
              //       ),
              //       const TextSpan(
              //         text: "How do I book a transport?\n\n",
              //         style: TextStyle(fontSize: 14,fontWeight: FontWeight.w600),
              //       ),
              //       const TextSpan(
              //         text: "When the payment is settled, you're welcome to book transport on My Pages\n\n",
              //       style: TextStyle(fontSize: 14)
              //       ),
              //       const TextSpan(
              //         text: "When will my item be delivered?\n\n",
              //         style: TextStyle(fontWeight: FontWeight.w600,fontSize: 14),
              //       ),
              //       const TextSpan(
              //         text: "Your order will be prepared within 2-5 days after the transport is booked.  You will receive a message by mail, text or phone when your item is on  its way. Please note, when making payment via Klarna, that the address  for home delivery must be the same as your invoicing address.\n\n",
              //         style: TextStyle(fontSize: 14)
              //       ),
              //     ],
              //   ),
              // ),

              const HeightGap(gap: 0.020),
            ],
          ),
        ),
      ),
    );
  }
}



class PurchaseInfoSheet extends StatefulWidget {
  final ScrollController scrollController;

  const PurchaseInfoSheet({super.key, required this.scrollController});

  @override
  State<PurchaseInfoSheet> createState() => _PurchaseInfoSheet();
}
class _PurchaseInfoSheet extends State<PurchaseInfoSheet> {

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CMSProvider>().fetchListingDetail();
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        controller: widget.scrollController,
        child: Padding(
          padding: EdgeInsets.only(
            left: 12, right: 12, top: 2,
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade400,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),

              Consumer<CMSProvider>(
                builder: (context, provider, _) {
                  return Html(
                    data: provider.listingDetail?.purchaseInfo ?? "",
                  );
                },
              ),

              //  Text(
              //   "Purchasing info",
              //   style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600,fontFamily: AppFonts.timesNewRoman),
              // ),
              //
              // const HeightGap(gap: 0.020),
              //
              // RichText(
              //   text: TextSpan(
              //     style:  TextStyle(
              //       fontSize: 14,
              //       fontWeight: FontWeight.w400,
              //       fontFamily: AppFonts.timesNewRoman,
              //       color: Colors.black,
              //     ),
              //     children: [
              //       const TextSpan(
              //         text: "Lorem Ipsum is simply dummy text of the printing and  typesetting industry. Lorem Ipsum has been the industry's standard dummy text ever since the 1500s, when an unknown printer took a galley of  type and scrambled it to make a type specimen book. \n\n",
              //       ),
              //       const TextSpan(
              //         text:
              //         "It has survived not  only five centuries, but also the leap into electronic typesetting,  remaining essentially unchanged. \n\n",
              //       ),
              //       const TextSpan(
              //         text: "It was popularised in the 1960s with  the release of Letraset sheets containing Lorem Ipsum passages, and more recently with desktop publishing software like Aldus PageMaker  including versions of Lorem Ipsum.\n\n",
              //       ),
              //       const TextSpan(
              //         text:
              //         "Lorem Ipsum is simply dummy text of the printing and  typesetting industry. Lorem Ipsum has been the industry's standard dummy text ever since the 1500s, when an unknown printer took a galley of  type and scrambled it to make a type specimen book. \n\n",
              //       ),
              //       const TextSpan(
              //         text: "It was popularised in the 1960s with  the release of Letraset sheets containing Lorem Ipsum passages, and more recently.\n\n",
              //       ),
              //     ],
              //   ),
              // ),

              const HeightGap(gap: 0.020),
            ],
          ),
        ),
      ),
    );
  }
}



class SubCategorySheet extends StatefulWidget {
  final ScrollController scrollController;

  const SubCategorySheet({super.key, required this.scrollController});

  @override
  State<SubCategorySheet> createState() => _SubCategorySheet();
}
class _SubCategorySheet extends State<SubCategorySheet> {

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        controller: widget.scrollController,
        child: Padding(
          padding: EdgeInsets.only(
            left: 12,right: 12,top: 2,
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade400,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),

              Text("Sub Category",
                style: TextStyle(
                  fontSize: 16,fontWeight: FontWeight.w600,fontFamily: AppFonts.timesNewRoman),
              ),

              const HeightGap(gap: 0.020),

              Consumer<BuyNowCategoryProvider>(
                  builder: (context, provider, _) {

                    if (provider.subCategoryLoading) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (provider.subCategories.isEmpty) {
                      return const Center(child: Text("No sub categories"));
                    }

                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: EdgeInsets.zero,
                      itemCount: provider.subCategories.length,
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,
                          crossAxisSpacing: 6,
                          mainAxisSpacing: 10,
                          mainAxisExtent: 120
                      ),
                      itemBuilder: (context, index) {
                        final item = provider.subCategories[index];
                        return _subCategoryCard(
                            title: item.subCategoryName,
                            price: "${item.totalItems} Items",
                            image: item.subCategoryLogo,

                            onTap: () {
                              Navigator.pop(context);

                              changeScreen(
                                context,
                                CategoryProduct(
                                  subCategoryName: item.subCategoryName,
                                  subCategoryId: item.subCategoryId,
                                ),
                              );
                            }
                            );
                        },
                    );
                  }),
            ],
          ),
        ),
      ),
    );
  }

  Widget _subCategoryCard({
    required String title,
    required String price,
    required String image,
    required VoidCallback onTap,
  })
  {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            /// Circular Image
            ClipOval(
              child: Image.network(
                image,
                height: 44,
                width: 44,
                fit: BoxFit.cover,
              ),
            ),

            const SizedBox(height: 4),

            Text(
              title,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),

            const SizedBox(height: 2),

            Text(
              price,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }
}


void openCommonBottomSheet({
  required BuildContext context,
  required Widget Function(ScrollController controller) builder,
  double initialSize = 0.6,
  double minSize = 0.5,
  double maxSize = 0.9,
})
{
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) {
      return DraggableScrollableSheet(
        initialChildSize: initialSize,
        minChildSize: minSize,
        maxChildSize: maxSize,
        expand: false,
        builder: (context, scrollController) {
          return Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius:
              BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: builder(scrollController),
          );
        },
      );
    },
  );
}