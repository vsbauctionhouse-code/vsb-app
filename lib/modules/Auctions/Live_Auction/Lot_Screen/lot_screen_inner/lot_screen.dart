import 'dart:async';

import 'package:Galleria/core/widgets/custom_buttons.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import '../../../../../core/common/navigation.dart';
import '../../../../../core/constant/colors.dart';
import '../../../../home/bottomsheet/filter_bottom_sheet.dart';
import '../../../../../core/widgets/carousel_custom_cards.dart';
import '../../../../../core/widgets/custom_appbar.dart';
import '../../../../../core/widgets/customtext_fields.dart';
import '../../../deposit/provider/current_bid_provider.dart';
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
    _searchController.dispose();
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
      final istEndDate = endDate.toLocal();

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

    String displayTime = getTimeLeft(widget.endDate);

    return Scaffold(
      backgroundColor: appWhite,
      appBar: CustomAppBar(
        title: "${widget.appBarTitle} - Lot",
      ),

      body:SingleChildScrollView(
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

              Consumer<AuctionProvider>(
                  builder: (context, provider, _) {
                    final isLoading = provider.isLotLoading(widget.auctionId);
                    final lots = provider.getLots(widget.auctionId);
                    final error = provider.getLotError(widget.auctionId);

                    if (isLoading && lots.isEmpty) {
                      return GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: 4,
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 10,
                          mainAxisExtent: 276,
                        ),
                        itemBuilder: (_, i) => const LotCardShimmer(),
                      );
                    }

                    if (error != null) {
                      return Padding(
                        padding: const EdgeInsets.only(top: 40),
                        child: Text(error, style: const TextStyle(color: Colors.red)),
                      );
                    }

                    if (lots.isEmpty) {
                      return const Padding(
                        padding: EdgeInsets.only(top: 40),
                        child: Text("No lots found"),
                      );
                    }

                    return Column(
                          children: [

                            if (isLoading)
                              const Padding(
                                padding: EdgeInsets.all(8),
                                child: CustomProgressIndicator()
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
                                return _LotBidCard(
                                  key: ValueKey(lot.id),
                                  auctionId: widget.auctionId,
                                  lotId: lot.id,
                                  image: lot.lotImage,
                                  timerText: getTimeLeft(widget.endDate),
                                  showTime: !isPastAuction,
                                  title: lot.lotName,
                                  label: isPastAuction ? "" : "Estimate Price",
                                  estimate: isPastAuction
                                      ? "Last bid amount"
                                      : isUpcomingAuction
                                          ? "Reserve Price"
                                          : "Current Bid",
                                  amount: isPastAuction ? "" : "${lot.estimatePrice} INR",
                                  reservePrice: isUpcomingAuction ? "${lot.reservePrice} INR" : null,
                                  onTap: () => changeScreen(context, LotDetailScreen(
                                    isPastAuction: isPastAuction,
                                    isUpcomingAuction: isUpcomingAuction,
                                    lotId: lot.id,
                                    favouriteStatus: lot.isFavourite,
                                    auctionId: widget.auctionId,
                                    showBottomBar: widget.appBarTitle.trim().toLowerCase() == "live auctions",
                                    auctionTime: formatDate(widget.endDate),
                                  )),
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

class _LotBidCard extends StatefulWidget {
  final String auctionId;
  final String lotId;
  final String image;
  final String timerText;
  final bool showTime;
  final String title;
  final String label;
  final String estimate;
  final String amount;
  final String? reservePrice;
  final VoidCallback onTap;

  const _LotBidCard({
    super.key,
    required this.auctionId,
    required this.lotId,
    required this.image,
    required this.timerText,
    required this.showTime,
    required this.title,
    required this.label,
    required this.estimate,
    required this.amount,
    this.reservePrice,
    required this.onTap,
  });

  @override
  State<_LotBidCard> createState() => _LotBidCardState();
}

class _LotBidCardState extends State<_LotBidCard> {
  late final CurrentBidProvider _bidProvider;

  @override
  void initState() {
    super.initState();
    _bidProvider = CurrentBidProvider()
      ..fetchCurrentBid(
        auctionId: widget.auctionId,
        lotId: widget.lotId,
      );
  }

  @override
  void dispose() {
    _bidProvider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _bidProvider,
      child: Consumer<CurrentBidProvider>(
        builder: (context, bidProvider, _) {
          final bidAmount = widget.reservePrice ??
              (bidProvider.isLoading
                  ? ''
                  : bidProvider.errorMessage != null
                      ? bidProvider.errorMessage!
                      : '${bidProvider.currentBid} INR');
          return CommonFilterCard(
            onTap: widget.onTap,
            image: widget.image,
            timerText: widget.timerText,
            showTime: widget.showTime,
            title: widget.title,
            label: widget.label,
            estimate: widget.estimate,
            amount: widget.amount,
            bidAmount: bidAmount,
          );
        },
      ),
    );
  }
}