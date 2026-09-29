import 'dart:async';
import 'package:Galleria/core/network/api_helper.dart';
import 'package:Galleria/core/services/navigation_service.dart';
import 'package:Galleria/core/utils/provider_ref.dart';
import 'package:Galleria/core/utils/run_after_build.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import '../../../../../core/constant/colors.dart';
import '../../../../../core/utils/time_date_format.dart';
import '../../../../../core/widgets/carousel_custom_cards.dart';
import '../../../../../core/widgets/custom_appbar.dart';
import '../../../../../core/widgets/customtext_fields.dart';
import '../../../provider/auction_provider.dart';
import '../Lot_Detail_screen/lot_detail_screen.dart';

class LotScreen extends StatefulWidget {
  final String auctionId;
  final String appBarTitle;
  final DateTime? startDate;
  final DateTime? endDate;
  final bool isPastAuction;
  final bool isUpcomingAuction;

  const LotScreen({
    super.key,
    required this.auctionId,
    required this.appBarTitle,
    required this.endDate,
    this.startDate,
    this.isPastAuction = false,
    this.isUpcomingAuction = false
  });

  @override
  State<LotScreen> createState() => _LotScreenState();
}

class _LotScreenState extends State<LotScreen> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    runAfterBuild(()async{await auctionProvider().fetchLotsByAuction(widget.auctionId);});
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    developerPrint("endDate   ${widget.endDate}");
    final isPastAuction = widget.appBarTitle == "Past Auctions";
    final isUpcomingAuction = widget.appBarTitle.toLowerCase().contains("upcoming auctions");

    return Scaffold(
      backgroundColor: appWhite,
      appBar: CustomAppBar(title: "${widget.appBarTitle} - Lot",),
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
                        itemCount: 10,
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
                            GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              padding: EdgeInsets.zero,
                              itemCount: lots.length,
                              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  crossAxisSpacing: 8,
                                  mainAxisSpacing: 10,
                                  mainAxisExtent: isPastAuction ? 240 : 256
                              ),
                              itemBuilder: (context, index) {
                                final lot = lots[index];
                                return CommonFilterCard(
                                  image: lot.lotImage,
                                  timerText: isUpcomingAuction?getTimeLeft(widget.startDate):getTimeLeft(widget.endDate),
                                  showTime: !isPastAuction,
                                  title: lot.lotName,
                                  label: isPastAuction ? "" : "Estimate Price",
                                  estimate: isPastAuction ? "Last bid amount" : isUpcomingAuction ? "Reserve Price" : "Current Bid",
                                  amount: isPastAuction ? "" : "${lot.estimatePrice} INR",
                                  bidAmount: isUpcomingAuction ? '${lot.reservePrice} INR' : '${lot.currentBid} INR',
                                  isPastAuction: isPastAuction ? false : true,
                                  onTap: (){
                                    NavigationService.push(
                                        LotDetailScreen(
                                              isPastAuction: isPastAuction,
                                              isUpcomingAuction: isUpcomingAuction,

                                              lotId: lot.id,
                                              favouriteStatus: lot.isFavourite,
                                              auctionId: widget.auctionId,
                                              showBottomBar: widget.appBarTitle.trim().toLowerCase() == "live auctions",
                                              auctionTime: formatDate(widget.endDate),
                                              bidAmount: "${lot.currentBid} INR",

                                    )
                                    );
                                  },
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
