import 'package:flutter/material.dart';

import '../constant/app_assets.dart';
import '../constant/colors.dart';
import 'custom_cached_image.dart';

class BidItemCard extends StatelessWidget {
  final String image;
  final String title;
  final String lastbid;
  final String amount;
  final String yourbid;
  final String bidAmount;
  final String buttonText;
  final String status;
  final VoidCallback onButtonTap;
  final VoidCallback? onFavouriteTap;

  const BidItemCard({
    super.key,
    required this.image,
    required this.title,
    required this.lastbid,
    required this.amount,
    required this.buttonText,
    required this.yourbid,
    required this.bidAmount,
    required this.status,
    required this.onButtonTap,
    this.onFavouriteTap,
  });

  @override
  Widget build(BuildContext context) {
    Color statusColor;

    String normalizedStatus = status.toUpperCase();

    if (normalizedStatus == "YOU WIN") {
      statusColor = Colors.green;
    } else if (normalizedStatus == "YOU LOSS") {
      statusColor = Colors.red;
    } else {
      statusColor = Colors.black;
    }

    String baseUrl = "http://192.168.1.16:5000";

    String finalImageUrl = "";

    if (image.startsWith("http")) {
      finalImageUrl = image;
    } else if (image.startsWith("/")) {
      finalImageUrl = "$baseUrl$image";
    } else {
      finalImageUrl = image;
    }

    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey),
          borderRadius: BorderRadius.circular(8),
          color: Colors.white,
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// Image
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: finalImageUrl.startsWith("http")
                        ? CustomCachedImage(
                            imageUrl: finalImageUrl,
                            height: 61,
                            width: 81,
                            fit: BoxFit.cover,
                            // errorBuilder: (context, error, stackTrace) {
                            //   return Image.asset(
                            //     AppAssets.imageNotFound,
                            //     height: 61,
                            //     width: 81,
                            //     fit: BoxFit.cover,
                            //   );
                            // },
                          )
                        : Image.asset(
                            AppAssets.imageNotFound,
                            height: 61,
                            width: 81,
                            fit: BoxFit.cover,
                          ),
                  ),

                  const SizedBox(width: 10),

                  /// Text Content
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        /// Title
                        Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        const SizedBox(height: 6),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Text(
                                  lastbid,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey,
                                  ),
                                ),
                                SizedBox(
                                  width: 6,
                                ),
                                Text(
                                  amount,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              status,
                              style: TextStyle(
                                fontSize: 12,
                                color: statusColor,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(6, 8, 6, 4),
              decoration: BoxDecoration(
                color: containerGrey,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(8),
                  bottomRight: Radius.circular(8),
                ),
              ),
              child: Column(
                children: [
                  /// Your Bid
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        yourbid,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.black54,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        bidAmount,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  if (normalizedStatus == "YOU LOSS") ...[
                    // const SizedBox(height: 4),
                    // SizedBox(
                    //   width: double.infinity,
                    //   height: 36,
                    //   child:
                    //   ElevatedButton(
                    //     onPressed: onButtonTap,
                    //     style: ElevatedButton.styleFrom(
                    //       backgroundColor: Colors.black,
                    //       elevation: 0,
                    //       shape: RoundedRectangleBorder(
                    //         borderRadius: BorderRadius.circular(8),
                    //       ),
                    //     ),
                    //     child: Text(
                    //       buttonText,
                    //       style: const TextStyle(
                    //         fontSize: 14,
                    //         fontFamily: 'regular',
                    //         color: Colors.white,
                    //         fontWeight: FontWeight.w600,
                    //       ),
                    //     ),
                    //   ),
                    // ),
                  ]
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PurchaseHisCard extends StatelessWidget {
  final String image;
  final String title;
  final String amount;

  const PurchaseHisCard({
    super.key,
    required this.image,
    required this.title,
    required this.amount,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey),
          borderRadius: BorderRadius.circular(8),
          color: Colors.white,
        ),
        child: Column(
          children: [
            /// TOP CONTENT
            Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// Image
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: image.startsWith('http')
                        ? CustomCachedImage(
                            imageUrl: image,
                            height: 70,
                            width: 90,
                            fit: BoxFit.cover,
                            // errorBuilder: (context, error, stackTrace) {
                            //   return Image.asset(
                            //     AppAssets.imageNotFound,
                            //     height: 160,
                            //     width: double.infinity,
                            //     fit: BoxFit.cover,
                            //   );
                            // },
                          )
                        : Image.asset(
                            image.isNotEmpty ? image : AppAssets.imageNotFound,
                            height: 70,
                            width: 90,
                            fit: BoxFit.cover,
                          ),
                  ),

                  const SizedBox(width: 10),

                  /// Text Content
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        /// Title
                        Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        const SizedBox(height: 8),

                        /// Last Bid + Amount
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Text(
                                  "Purchase Price",
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontFamily: 'regular',
                                    color: themeBlack,
                                  ),
                                ),
                                SizedBox(
                                  width: 6,
                                ),
                                Text(
                                  '$amount INR',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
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
