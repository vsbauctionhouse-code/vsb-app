import 'package:flutter/material.dart';

import '../../../../../core/constant/app_fonts.dart';
import '../../../../../core/constant/colors.dart';
import '../../../../../core/services/navigation_service.dart';
import '../../../../../core/widgets/custom_appbar.dart';
import '../../../../../core/widgets/custom_text.dart';
import '../../../../../core/widgets/shimmer_effects.dart';
import '../../../model/bid_history_model.dart';
import '../../../provider/auction_provider.dart';

/// A titled block shown directly on the product page.
class DetailSection extends StatelessWidget {
  final String title;
  final Widget child;

  const DetailSection({super.key, required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: primaryColor,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 13,
                fontFamily: AppFonts.helvetica,
                color: themeBlack,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

/// The highest 5 bids, with a button that opens the full list.
class BidHistorySection extends StatelessWidget {
  static const int previewCount = 5;

  final AuctionProvider loader;
  final VoidCallback onRetry;

  const BidHistorySection({
    super.key,
    required this.loader,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: loader,
      builder: (context, _) {
        final history = loader.history;

        if (history.isEmpty) {
          if (loader.isLoading) return buildBidHistoryShimmer();
          if (loader.error != null) {
            return Center(
              child: TextButton(
                onPressed: onRetry,
                child: const CustomText(
                  text: "Could not load the bids. Tap to try again.",
                  fontSize: 13,
                ),
              ),
            );
          }
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Center(
              child: CustomText(
                text: "No bids were placed.",
                fontSize: 14,
                color: Colors.black54,
              ),
            ),
          );
        }

        return Column(
          children: [
            for (var i = 0; i < history.length && i < previewCount; i++)
              BidHistoryRow(number: i + 1, bid: history[i]),
            if (history.length > previewCount)
              TextButton(
                onPressed: () =>
                    NavigationService.push(BidHistoryScreen(loader: loader)),
                child: CustomText(
                  text: "View more (${history.length})",
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  decoration: TextDecoration.underline,
                ),
              ),
          ],
        );
      },
    );
  }
}

/// All bids of one product. Uses the product page's loader, so new bids
/// appear here too.
class BidHistoryScreen extends StatelessWidget {
  final AuctionProvider loader;

  const BidHistoryScreen({super.key, required this.loader});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appWhite,
      appBar: const CustomAppBar(title: "Bid History"),
      body: ListenableBuilder(
        listenable: loader,
        builder: (context, _) => ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: loader.history.length,
          itemBuilder: (context, index) =>
              BidHistoryRow(number: index + 1, bid: loader.history[index]),
        ),
      ),
    );
  }
}

class BidHistoryRow extends StatelessWidget {
  final int number;
  final BidHistory bid;

  const BidHistoryRow({super.key, required this.number, required this.bid});

  @override
  Widget build(BuildContext context) {
    final date = DateTime.tryParse(bid.addedDate)?.toLocal();

    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 15,
            backgroundColor: themeBlack,
            child: CustomText(
              text: "$number",
              fontSize: 14,
              color: appWhite,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: CustomText(
              text: "Bid by ${bid.userName}",
              fontSize: 13,
              color: Colors.black54,
              fontWeight: FontWeight.w500,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              CustomText(
                text: "${bid.bidAmount} INR",
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
              if (date != null) ...[
                const SizedBox(height: 2),
                CustomText(
                  text: "${date.day}-${date.month}-${date.year} "
                      "${date.hour.toString().padLeft(2, '0')}:"
                      "${date.minute.toString().padLeft(2, '0')}",
                  fontSize: 11,
                  color: Colors.black54,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
