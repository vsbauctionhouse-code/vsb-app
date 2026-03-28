import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import '../../../../../core/common/navigation.dart';
import '../../../../../core/constant/colors.dart';
import '../../../../../core/widgets/Filter_BottomSheet.dart';
import '../../../../../core/widgets/carousal_custom_cards widget.dart';
import '../../../../../core/widgets/custom_appbar.dart';
import '../../../../../core/widgets/customtext_fields.dart';
import '../../../deposit/provider/currentBid_provider.dart';
import '../../../provider/auction_provider.dart';
import '../Lot_Detail_screen/lot_detail_screen.dart';

class LotScreen extends StatefulWidget {
  final String auctionId;
  final String appBarTitle;
  final DateTime? endDate;
  final bool isPastAuction;
  final bool isUpcomingAuction;

  const LotScreen({
    super.key,
    required this.auctionId,
    required this.appBarTitle,required this.endDate,
    this.isPastAuction = false,this.isUpcomingAuction = false
  });

  @override
  State<LotScreen> createState() => _LotScreenState();
}

class _LotScreenState extends State<LotScreen> {

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuctionProvider>().fetchLotsByAuction(widget.auctionId);
    });
  }

  final TextEditingController _searchController = TextEditingController();

  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose(); // 🔥 add this
    super.dispose();
  }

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
              child: FilterBottomSheet(scrollController: scrollController),
            );
          },
        );
      },
    );
  }
  @override
  Widget build(BuildContext context) {

    final isPastAuction = widget.appBarTitle == "Past Auctions";
    final isUpcomingAuction = widget.appBarTitle.toLowerCase().contains("upcoming auctions");

    String getTimeLeft(DateTime? endDate) {
      if (endDate == null) return "";

      final now = DateTime.now();
      final istEndDate = endDate.toLocal(); // ✅ convert to IST

      final difference = istEndDate.difference(now);

      if (difference.isNegative) return "Ended";

      final days = difference.inDays;
      final hours = difference.inHours % 24;

      return "${days}d ${hours}h";
    }

    String formatDate(DateTime? date) {
      if (date == null) return "";

      final istDate = date.toLocal(); // ✅ convert to IST

      return DateFormat('MMM dd, hh:mm a').format(istDate);
    }

    String displayTime = "";

    if (widget.endDate != null) {
      displayTime = widget.isPastAuction
          ? formatDate(widget.endDate)
          : getTimeLeft(widget.endDate);
    }

    return Scaffold(
      backgroundColor: appWhite,
      appBar: CustomAppBar(
        title: "${widget.appBarTitle} - Lot",
      ),

      body:  SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10.0,horizontal: 10),
                child: Column(
                  children: [
                    SearchFilterRow(
                      controller: _searchController,
                      onChanged: (value) {
                        if (_debounce?.isActive ?? false) _debounce!.cancel();
                        _debounce = Timer(const Duration(milliseconds: 500), () {
                          context.read<AuctionProvider>().fetchLotsByAuction(
                            widget.auctionId, search: value,);
                        });
                      },
                      // onFilterTap: () {
                      //   openFilterBottomSheet(context);
                      //   },
                    ),
                    SizedBox(height: 10,),

                    /// 🔥 ONLY THIS REBUILDS
                    Consumer<AuctionProvider>(
                        builder: (context, provider, _) {
                          final isLoading = provider.isLotLoading(widget.auctionId);
                          final lots = provider.getLots(widget.auctionId);
                          final error = provider.getLotError(widget.auctionId);

                          /// ✅ FIRST LOAD ONLY
                          if (isLoading && lots.isEmpty) {
                            return GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: 4,
                              gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 8,
                                mainAxisSpacing: 10,
                                mainAxisExtent: 276,
                              ),
                              itemBuilder: (_, _) => const LotCardShimmer(),
                            );
                          }

                          /// ❌ ERROR
                          if (error != null) {
                            return Padding(
                              padding: const EdgeInsets.only(top: 40),
                              child: Text(error, style: const TextStyle(color: Colors.red)),
                            );
                          }

                          /// ❌ EMPTY
                          if (lots.isEmpty) {
                            return const Padding(
                              padding: EdgeInsets.only(top: 40),
                              child: Text("No lots found"),
                            );
                          }

                          return
                            Column(
                          children: [

                            if (isLoading)
                              const Padding(
                                padding: EdgeInsets.all(8),
                                child: CircularProgressIndicator(strokeWidth: 2),
                              ),

                            GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              padding: EdgeInsets.zero,
                              itemCount: lots.length,
                              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  crossAxisSpacing: 8,
                                  mainAxisSpacing: 10,
                                  mainAxisExtent: 256
                              ),
                              itemBuilder: (context, index) {
                                final lot = lots[index];
                                return ChangeNotifierProvider(
                                    create: (_) => CurrentBidProvider()
                                      ..fetchCurrentBid(
                                        auctionId: widget.auctionId,
                                        lotId: lot.id,
                                      ),
                                    child: Consumer<CurrentBidProvider>(
                                        builder: (context, bidProvider, _) {
                                          String bidText = "0 INR";

                                          if (bidProvider.isLoading) {
                                            bidText = "Loading...";
                                          } else if (bidProvider.errorMessage != null) {
                                            bidText = "0 INR";
                                          } else {
                                            bidText = "${bidProvider.currentBid} INR";
                                          }
                                          return CommonFilterCard(
                                            image: lot.lotImage,
                                            timerText: getTimeLeft(widget.endDate),
                                            title: lot.lotName,
                                            showTime: !isPastAuction,
                                            label: isPastAuction ? "" : "Estimate Price",

                                            // ✅ change estimate text
                                            // estimate: isPastAuction ? "Last bid amount" : "Current Bid",
                                            estimate: isPastAuction
                                                ? "Last bid amount"
                                                : isUpcomingAuction
                                                ? "Reserve Price"
                                                : "Current Bid",
                                            // ✅ hide amount if past auction
                                            amount: isPastAuction ? "" : "${lot.estimatePrice} INR",
                                            // bidAmount: bidText,
                                            bidAmount: isUpcomingAuction
                                                ? "${lot.reservePrice} INR"
                                                : bidProvider.isLoading
                                                ? ""
                                                : bidProvider.errorMessage != null
                                                ? bidProvider.errorMessage!
                                                : "${bidProvider.currentBid} INR",
                                            onTap: () {
                                              changeScreen(context, LotDetailScreen(
                                                  isPastAuction: isPastAuction,
                                                  isUpcomingAuction: isUpcomingAuction,
                                                  lotId: lot.id,
                                                  auctionId: widget.auctionId,
                                                  showBottomBar:widget.appBarTitle.trim().toLowerCase() == "live auctions",
                                                  auctionTime:formatDate(widget.endDate)));
                                              },
                                          );
                                          },
                                    ),
                                );
                                },
                            ),
                          ],
                        );
                        })
                  ],
                ),
              ),
            ),
    );
  }
}
class LotCardShimmer extends StatelessWidget {
  const LotCardShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}