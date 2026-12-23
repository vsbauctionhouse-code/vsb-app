import 'package:Galleria/modules/Auctions/live_auction/live_auction_all/live_auction_all.dart';
import 'package:Galleria/modules/Auctions/live_auction/live_auction_screen/live_auction_screen.dart';
import 'package:Galleria/modules/Auctions/provider/auction_provider.dart';

import 'package:Galleria/core/constant/app_fonts.dart';
import 'package:Galleria/core/constant/colors.dart';
import 'package:Galleria/core/utils/run_after_build.dart';
import 'package:Galleria/modules/Auctions/model/auction_model.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

import '../../modules/profile/address_book/address_book_screen/address_book.dart';
import '../../modules/profile/address_book/provider/address_provider.dart';
import '../common/dimensions.dart';
import '../constant/app_assets.dart';
import '../services/navigation_service.dart';
import '../utils/provider_ref.dart';
import '../utils/time_date_format.dart';
import 'custom_buttons.dart';
import 'custom_cached_image.dart';

class CommonCarouselSection extends StatefulWidget {
  final String sectionTitle;
  final List<Auction> auctions;
  final bool isLoading;
  final Function(Auction auction) onAuctionTap;
  final bool showTime;
  final bool isLive;
  final bool isUpcoming;
  final bool isVertical;

  const CommonCarouselSection({
    super.key,
    required this.sectionTitle,
    required this.auctions,
    required this.isLoading,
    required this.onAuctionTap,
    this.showTime = true,
    this.isLive = false,
    this.isUpcoming = false,
    this.isVertical = false,
  });

  @override
  State<CommonCarouselSection> createState() => _CommonCarouselSectionState();
}

class _CommonCarouselSectionState extends State<CommonCarouselSection> {
  int _currentIndex = 0;

  String getTimeLeft(DateTime? endDate) {
    if (endDate == null) return "";
    final difference = endDate.difference(DateTime.now());

    if (difference.isNegative) {
      if (widget.isUpcoming) {
        runAfterBuild(() async {
          final auctionProviders = auctionProvider();
          await auctionProviders.fetchAuctions('upcoming');
          await auctionProviders.fetchAuctions('live');
        });

        return "";
      }

      return "Ended";
    }

    // if (difference.isNegative) return "Ended";

    final days = difference.inDays;
    final hours = difference.inHours % 24;
    final minutes = difference.inMinutes % 60;

    return "${days}d ${hours}h ${minutes}m";
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isLoading) {
      return _buildShimmer();
    }

    if (widget.auctions.isEmpty) {
      return const SizedBox();
    }

    final currentAuction = widget.auctions[_currentIndex];

    if (widget.isVertical) {
      return ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: widget.auctions.length,
        separatorBuilder: (_, __) => const SizedBox(height: 15),
        itemBuilder: (context, index) {
          final auction = widget.auctions[index];

          return _buildAuctionItem(auction);
        },
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const HeightGap(gap: 0.015),
        GestureDetector(
          onTap: () => widget.onAuctionTap(currentAuction),
          child: CarouselSlider.builder(
            itemCount: widget.auctions.length,
            itemBuilder: (context, index, _) {
              final auction = widget.auctions[index];

              return CustomCachedImage(
                imageUrl: auction.auctionImage,
                width: double.infinity,
                borderRadius: 8,
                fit: BoxFit.cover,
                // errorBuilder: (_, e, __) =>
                //     Image.asset(AppAssets.imageNotFound,width: double.infinity,fit: BoxFit.cover),
              );
            },
            options: CarouselOptions(
              autoPlay: true,
              height: 180,
              viewportFraction: 0.95,
              enlargeCenterPage: true,
              onPageChanged: (index, _) {
                setState(() => _currentIndex = index);
              },
            ),
          ),
        ),
        const HeightGap(gap: 0.010),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  currentAuction.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      fontFamily: AppFonts.helvetica),
                ),
              ),
              widget.showTime
                  ? Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: cardBgColor,
                        borderRadius: BorderRadius.circular(28),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.access_time,
                              size: 16, color: Colors.grey),
                          const SizedBox(width: 4),
                          Text(
                            getTimeLeft(widget.isLive
                                ? currentAuction.endDate
                                : currentAuction.startDate),
                            style: const TextStyle(
                                fontSize: 13, color: Colors.grey),
                          ),
                        ],
                      ),
                    )
                  : const SizedBox(),
            ],
          ),
        ),
        const HeightGap(gap: 0.010),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            widget.auctions.length,
            (index) => AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              height: 6,
              width: _currentIndex == index ? 18 : 6,
              decoration: BoxDecoration(
                color: _currentIndex == index
                    ? primaryColor
                    : Colors.grey.shade400,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAuctionItem(Auction auction) {
    return GestureDetector(
      onTap: () => widget.onAuctionTap(auction),
      child: Container(
        decoration: BoxDecoration(
          color: appWhite,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: Colors.grey.shade200,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomCachedImage(
              imageUrl: auction.auctionImage,
              width: double.infinity,
              height: 180,
              borderRadius: 8,
              fit: BoxFit.cover,
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      auction.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        fontFamily: AppFonts.helvetica,
                      ),
                    ),
                  ),
                  if (widget.showTime) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: cardBgColor,
                        borderRadius: BorderRadius.circular(28),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.access_time,
                            size: 15,
                            color: Colors.grey,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            getTimeLeft(
                              widget.isLive
                                  ? auction.endDate
                                  : auction.startDate,
                            ),
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AuctionCard extends StatelessWidget {
  final Auction auction;
  final VoidCallback onAuctionTap;
  final bool showTime;

  const AuctionCard({
    super.key,
    required this.auction,
    required this.onAuctionTap,
    this.showTime = true,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: GestureDetector(
        onTap: onAuctionTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomCachedImage(
              imageUrl: auction.auctionImage,
              width: double.infinity,
              borderRadius: 16,
              height: 170,
              fit: BoxFit.cover,
            ),
            const HeightGap(gap: 0.010),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    auction.title,
                    style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Colors.black),
                  ),
                ),
                showTime
                    ? Row(
                        children: [
                          const Icon(Icons.access_time,
                              size: 14, color: Colors.grey),
                          const SizedBox(width: 4),
                          Text(
                            getTimeLeft(auction.startDate),
                            style: const TextStyle(
                                fontSize: 12, color: Colors.grey),
                          ),
                        ],
                      )
                    : const SizedBox(),
              ],
            ),
            const HeightGap(gap: 0.015),
          ],
        ),
      ),
    );
  }
}

Widget _buildShimmer() {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          shimmerBox(
            height: 180,
            radius: BorderRadius.circular(8),
          ),
          const HeightGap(gap: 0.012),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: shimmerBox(height: 16),
              ),
              const SizedBox(width: 12),
              shimmerBox(height: 14, width: 50),
            ],
          ),
          const HeightGap(gap: 0.012),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              3,
              (index) => Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                height: 6,
                width: index == 0 ? 18 : 6,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

Widget shimmerBox({
  double height = 12,
  double width = double.infinity,
  BorderRadius? radius,
}) {
  return Container(
    height: height,
    width: width,
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: radius ?? BorderRadius.circular(6),
    ),
  );
}

class CommonItemCard extends StatelessWidget {
  final String image;
  final String title;
  final String label;
  final String amount;
  final String buttonText;
  final VoidCallback onButtonTap;
  final VoidCallback? onFavouriteTap;
  final bool isFavourite;
  final VoidCallback? onTap;
  final bool isDisabled;

  const CommonItemCard({
    super.key,
    required this.image,
    required this.title,
    required this.label,
    required this.amount,
    required this.buttonText,
    required this.onButtonTap,
    required this.isFavourite,
    required this.onFavouriteTap,
    this.onTap,
    required this.isDisabled,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 220,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(8),
          color: Colors.white,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: image.startsWith('http')
                        ? CustomCachedImage(
                            imageUrl: image,
                            height: 158,
                            borderRadius: 8,
                            width: double.infinity,
                            fit: BoxFit
                                .cover, // errorBuilder: (context, error, stackTrace) {
                            //   return Image.asset(
                            //     AppAssets.imageNotFound,
                            //     height: 160,width: double.infinity,fit: BoxFit.cover);
                            // },
                          )
                        : Image.asset(
                            image.isNotEmpty ? image : AppAssets.imageNotFound,
                            height: 160,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: InkWell(
                      onTap: onFavouriteTap,
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: cardBgColor.withValues(alpha: 0.89),
                            shape: BoxShape.circle,
                          ),
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 200),
                            child: Icon(
                              isFavourite
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              key: ValueKey(isFavourite),
                              size: 16,
                              color: isFavourite ? themeRed : themeBlack,
                            ),
                          )),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    fontFamily: AppFonts.helvetica,
                    color: themeBlack),
              ),
            ),
            const HeightGap(gap: 0.004),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: cardBgColor,
                  borderRadius:
                      BorderRadius.vertical(bottom: Radius.circular(6)),
                ),
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          label,
                          style: TextStyle(
                              fontSize: 12,
                              color: themeBlack.withValues(alpha: 0.8),
                              fontWeight: FontWeight.w400,
                              fontFamily: AppFonts.helvetica),
                        ),
                        Text(
                          amount,
                          style: TextStyle(
                              fontSize: 12,
                              color: themeBlack.withValues(alpha: 0.8),
                              fontWeight: FontWeight.w400,
                              fontFamily: AppFonts.helvetica),
                        ),
                      ],
                    ),
                    const HeightGap(gap: 0.01),
                    Divider(
                      height: 1,
                      thickness: 0.5,
                      color: themeBlack.withValues(alpha: 0.2),
                    ),
                    const HeightGap(gap: 0.01),
                    AppButton(
                      text: buttonText,
                      onTap: isDisabled ? null : onButtonTap,
                      backgroundColor: isDisabled ? Colors.grey : primaryColor,
                      textColor: isDisabled ? lightWhite : themeBlack2,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CommonCategoryCard extends StatelessWidget {
  final String image;
  final String title;
  final String label;
  final VoidCallback? onFavouriteTap;
  final VoidCallback? onTap;

  const CommonCategoryCard(
      {super.key,
      required this.image,
      required this.title,
      required this.label,
      this.onFavouriteTap,
      this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        color: cardBgColor,
        width: 200,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                image.startsWith('http')
                    ? CustomCachedImage(
                        borderRadius: 0,
                        imageUrl: image,
                        height: 160,
                        width: double.infinity,
                        fit: BoxFit.fill,
                        // errorBuilder: (context, error, stackTrace) {
                        //   return Image.asset(
                        //     AppAssets.fruitBasket,
                        //     height: 160,
                        //     width: double.infinity,
                        //     fit: BoxFit.cover,
                        //   );
                        // },
                      )
                    : Image.asset(
                        image,
                        height: 160,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
              ],
            ),
            const SizedBox(height: 10),
            Column(
              children: [
                Center(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        fontFamily: AppFonts.helvetica,
                        color: themeBlack.withValues(alpha: 0.8)),
                  ),
                ),
                const HeightGap(gap: 0.0030),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      fontFamily: AppFonts.helvetica,
                      color: themeBlack.withValues(alpha: 0.8)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class CommonFilterCard extends StatelessWidget {
  final String image;
  final String timerText;
  final String title;
  final String label;
  final String estimate;
  final String amount;
  final String bidAmount;
  final VoidCallback? onTap;
  final bool showTime;
  final bool others;
  final bool isPastAuction;

  const CommonFilterCard(
      {super.key,
      required this.image,
      required this.timerText,
      required this.title,
      required this.label,
      required this.estimate,
      required this.amount,
      required this.bidAmount,
      this.onTap,
      this.showTime = true,
      this.others = false,
      this.isPastAuction = true});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Container(
        width: 220,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(8),
          color: appWhite,
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(0, 2, 0, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(4.0),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: image.startsWith('http')
                          ? CustomCachedImage(
                              imageUrl: image,
                              height: 160,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            )
                          : Image.asset(
                              image.isNotEmpty
                                  ? image
                                  : AppAssets.imageNotFound,
                              height: 160,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                    ),
                  ),
                  showTime
                      ? Positioned(
                          top: 12,
                          left: 10,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: cardBgColor.withValues(alpha: 0.89),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.access_time,
                                    size: 12, color: Colors.black),
                                SizedBox(width: 2),
                                Text(
                                  timerText,
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      : const SizedBox(),
                ],
              ),
              const HeightGap(gap: 0.010),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4.0),
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      fontFamily: AppFonts.helvetica,
                      color: themeBlack),
                ),
              ),
              const SizedBox(height: 2),
              if (isPastAuction) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        label,
                        style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w400,
                            fontFamily: AppFonts.helvetica,
                            color: themeBlack.withValues(alpha: 0.8)),
                      ),
                      Text(
                        amount,
                        style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w400,
                            fontFamily: AppFonts.helvetica,
                            color: themeBlack.withValues(alpha: 0.8)),
                      ),
                    ],
                  ),
                ),
              ],
              if (!others) ...[
                const HeightGap(gap: 0.0040),
                Expanded(
                  child: Container(
                    width: double.infinity,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                    decoration: BoxDecoration(
                      color: cardBgColor,
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(8),
                        bottomRight: Radius.circular(8),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            estimate,
                            maxLines: 1,
                            style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w400,
                                fontFamily: AppFonts.helvetica,
                                color: themeBlack.withValues(alpha: 0.8)),
                          ),
                        ),
                        Flexible(
                          child: Text(
                            bidAmount,
                            maxLines: 1,
                            textAlign: TextAlign.end,
                            style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w400,
                                fontFamily: AppFonts.helvetica,
                                color: themeBlack.withValues(alpha: 0.8)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ]
            ],
          ),
        ),
      ),
    );
  }
}

class LotDetailCard extends StatelessWidget {
  final String image;
  final String title;
  final String label;
  final VoidCallback? onTap;

  const LotDetailCard({
    super.key,
    required this.image,
    required this.title,
    required this.label,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Container(
        width: 220,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(8),
          color: Colors.white,
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: _buildImage(),
              ),
              // ClipRRect(
              //   borderRadius: BorderRadius.circular(8),
              //   child:
              //
              //   Image.asset(image,
              //     height: 100,
              //     width: double.infinity,
              //     fit: BoxFit.cover,
              //   ),
              // ),
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImage() {
    if (image.startsWith('http')) {
      return CustomCachedImage(
        imageUrl: image,
        height: 100,
        width: double.infinity,
        fit: BoxFit.cover,
        // loadingBuilder: (context, child, loadingProgress) {
        //   if (loadingProgress == null) return child;
        //   return const SizedBox(
        //     height: 100,
        //     child: Center(
        //       child: CircularProgressIndicator(strokeWidth: 2),
        //     ),
        //   );
        // },
        // errorBuilder: (context, error, stackTrace) {
        //   return Image.asset(
        //     AppAssets.imageNotFound,
        //     height: 100,
        //     width: double.infinity,
        //     fit: BoxFit.cover,
        //   );
        // },
      );
    }

    return Image.asset(
      image,
      height: 100,
      width: double.infinity,
      fit: BoxFit.cover,
    );
  }
}

class InfoCard extends StatelessWidget {
  final String? sellerName;
  final String? sellerMobile;
  final String? sellerEmail;
  final String? sellerImage;

  const InfoCard(
      {super.key,
      required this.sellerMobile,
      required this.sellerEmail,
      required this.sellerImage,
      required this.sellerName});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: cardBgColor,
      width: double.infinity,
      child: Padding(
        padding: const EdgeInsets.all(6.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Seller Info",
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  fontSize: 13,
                  fontFamily: AppFonts.helvetica,
                  fontWeight: FontWeight.w700,
                  color: themeBlack.withValues(alpha: 0.8)),
            ),

            /// TOP CONTENT
            Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// Image
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: sellerImage != null && sellerImage!.isNotEmpty
                        ? CustomCachedImage(
                            imageUrl: sellerImage!,
                            height: 80,
                            width: 80,
                            fit: BoxFit.cover,
                            // errorBuilder: (_, e, __) =>
                            //     Image.asset(AppAssets.phoneUser, height: 80, width: 90),
                          )
                        : Image.asset(
                            AppAssets.phoneUser,
                            height: 80,
                            width: 80,
                          ),
                  ),

                  const SizedBox(width: 12),

                  /// Text Content
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        HeightGap(gap: 0.005),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Image.asset(
                                  AppAssets.profile,
                                  height: 18,
                                  width: 18,
                                  fit: BoxFit.cover,
                                ),
                                SizedBox(
                                  width: 6,
                                ),
                                Text(
                                  sellerName ?? "Lorem Ipsum Dollar",
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontFamily: AppFonts.helvetica,
                                    color: themeBlack.withValues(alpha: 0.8),
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        SizedBox(
                          height: 8,
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Image.asset(
                                  AppAssets.call,
                                  height: 18,
                                  width: 18,
                                  fit: BoxFit.cover,
                                ),
                                SizedBox(
                                  width: 6,
                                ),
                                Text(
                                  sellerMobile ?? "+44 09876543210",
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontFamily: AppFonts.helvetica,
                                    color: themeBlack.withValues(alpha: 0.8),
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        SizedBox(
                          height: 8,
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Image.asset(
                                  AppAssets.sms,
                                  height: 18,
                                  width: 18,
                                  fit: BoxFit.cover,
                                ),
                                SizedBox(
                                  width: 6,
                                ),
                                Text(
                                  sellerEmail ?? "example123@gmail.com",
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontFamily: AppFonts.helvetica,
                                    color: themeBlack.withValues(alpha: 0.8),
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class BuyNowCard extends StatelessWidget {
  final String image;
  final String timerText;
  final String title;
  final String estimate;
  final String estAmount;
  final VoidCallback? onFavouriteTap;
  final bool? isFavourite;
  final VoidCallback? onTap;

  const BuyNowCard({
    super.key,
    required this.image,
    required this.timerText,
    required this.title,
    required this.estimate,
    required this.estAmount,
    this.onFavouriteTap,
    this.isFavourite,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Container(
        width: 220,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(8),
          color: Colors.white,
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(0, 2, 0, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: image.startsWith('http')
                          ? CustomCachedImage(
                              imageUrl: image,
                              height: 137,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            )
                          : Image.asset(
                              image.isNotEmpty
                                  ? image
                                  : AppAssets.imageNotFound,
                              height: 137,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                    ),
                  ),
                  if (isFavourite != null)
                    Positioned(
                      top: 10,
                      right: 10,
                      child: InkWell(
                        onTap: onFavouriteTap,
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 200),
                            child: Icon(
                              isFavourite!
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              key: ValueKey(isFavourite),
                              size: 16,
                              color: isFavourite! ? themeRed : themeBlack,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const HeightGap(gap: 0.010),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4.0),
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      fontFamily: AppFonts.helvetica),
                ),
              ),
              const HeightGap(gap: 0.0026),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                decoration: BoxDecoration(
                  color: cardBgColor,
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(7),
                    bottomRight: Radius.circular(7),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      estimate,
                      style: const TextStyle(
                          fontSize: 12,
                          color: Colors.black54,
                          fontFamily: AppFonts.helvetica),
                    ),
                    Text(
                      estAmount,
                      style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.black,
                          fontFamily: AppFonts.helvetica),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class DeliveryOptionSection extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onChanged;

  DeliveryOptionSection({
    super.key,
    required this.selectedIndex,
    required this.onChanged,
  });

  final List<Map<String, String>> options = [
    {
      "title": "Pick up your order from museum",
      "subtitle":
          "Select this option if you prefer to collect your order directly from the museum.",
    },
    {
      "title": "Get your antique delivered to you",
      "subtitle":
          "Select this option if you want your order delivered from the museum to you.",
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      color: cardBgColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "How would you like to receive your order?",
            style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                fontFamily: AppFonts.timesNewRoman),
          ),
          const HeightGap(gap: 0.0010),
          const Text(
            "Choose one option to continue",
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w400,
                fontFamily: AppFonts.helvetica),
          ),
          const HeightGap(gap: 0.010),

          /// Options
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: options.length,
            separatorBuilder: (_, i) => const SizedBox(height: 4),
            itemBuilder: (context, index) {
              final isSelected = selectedIndex == index;
              return GestureDetector(
                onTap: () {
                  onChanged(index);
                },
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isSelected ? primaryColor : appWhite,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: isSelected ? primaryColor : Colors.grey.shade300,
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      /// Text
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              options[index]["title"]!,
                              style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: themeBlack,
                                  fontFamily: AppFonts.helvetica),
                            ),
                            const HeightGap(gap: 0.010),
                            Text(
                              options[index]["subtitle"]!,
                              style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                  fontFamily: AppFonts.helvetica),
                            ),
                          ],
                        ),
                      ),

                      /// Radio
                      Icon(
                        isSelected
                            ? Icons.radio_button_checked
                            : Icons.radio_button_off,
                        color: isSelected ? themeBlack : Colors.grey.shade600,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class ShippingAddSection extends StatefulWidget {
  const ShippingAddSection({super.key});

  @override
  State<ShippingAddSection> createState() => _ShippingAddSectionState();
}

class _ShippingAddSectionState extends State<ShippingAddSection> {
  bool isBillingSame = false;

  @override
  Widget build(BuildContext context) {
    return Consumer<AddressProvider>(builder: (context, provider, child) {
      // final addressList = provider.userAddressResponse.data ?? [];
      final address = provider.selectedAddress;
      // final address = addressList.isNotEmpty ? addressList.first : null;

      return Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: cardGrey,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Shipping Address",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                GestureDetector(
                    onTap: () {
                      NavigationService.push(AddressBook());
                    },
                    child: Icon(Icons.edit, size: 18)),
              ],
            ),
            const HeightGap(gap: 0.0030),
            if (address != null)
              Text(
                "${address.addressLine1 ?? ''}, "
                "${address.addressLine2 ?? ''}, "
                "${address.locality ?? ''} - "
                "${address.pincode ?? ''}",
                style: const TextStyle(fontSize: 13, color: Colors.black87),
              )
            else
              const Text(
                "No address available",
                style: TextStyle(fontSize: 13),
              ),
            // const Text(
            //   "285 CMT8, D.10, HCM city lorem ipsum lorem ipsum",
            //   style: TextStyle(
            //     fontSize: 13,
            //     color: Colors.black87,
            //   ),
            // ),
            const HeightGap(gap: 0.010),

            // DashedDivider(color: greyColor),
            //
            // Row(
            //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
            //   children: [
            //     const Text(
            //       "Billing Address",
            //       style: TextStyle(
            //         fontSize: 14,
            //         fontWeight: FontWeight.w600,
            //       ),
            //     ),
            //     Checkbox(
            //       activeColor: Colors.black,
            //       value: isBillingSame,
            //       onChanged: (value) {
            //         setState(() {
            //           isBillingSame = value ?? false;
            //         });
            //       },
            //       materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            //     ),
            //   ],
            // ),
            // Text(
            //   "Same as shipping address",
            //   style: const TextStyle(
            //     fontSize: 13,
            //     color: Colors.black54,
            //   ),
            // ),
          ],
        ),
      );
    });
  }
}

class DashedDivider extends StatelessWidget {
  final Color color;
  final double height;

  const DashedDivider({
    super.key,
    this.color = Colors.grey,
    this.height = 1,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final dashWidth = 6.0;
        final dashSpace = 4.0;
        final dashCount =
            (constraints.maxWidth / (dashWidth + dashSpace)).floor();

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(dashCount, (_) {
            return SizedBox(
              width: dashWidth,
              height: height,
              child: DecoratedBox(
                decoration: BoxDecoration(color: color),
              ),
            );
          }),
        );
      },
    );
  }
}
