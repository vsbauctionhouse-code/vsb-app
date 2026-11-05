import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../modules/profile/cms/model/invoice_history_model.dart';
import '../constant/app_assets.dart';
import '../constant/app_fonts.dart';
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


class InvoiceCard extends StatelessWidget {
  const InvoiceCard({super.key, required this.invoice, required this.onView});

  final InvoiceHistoryData invoice;
  final VoidCallback onView;

  static final _money =
  NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

  @override
  Widget build(BuildContext context) {
    final product = invoice.productId;
    final image = (product?.productPhotos.isNotEmpty ?? false)
        ? product!.productPhotos.first
        : '';
    final date = invoice.invoiceDate == null
        ? '-'
        : DateFormat('dd MMM yyyy').format(invoice.invoiceDate!.toLocal());

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: appWhite,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: themeBlack.withValues(alpha: 0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  width: 72,
                  height: 72,
                  child: image.isEmpty
                      ? _imageFallback()
                      : CachedNetworkImage(
                    imageUrl: image,
                    fit: BoxFit.cover,
                    errorWidget: (_, __, ___) => _imageFallback(),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product?.productName ?? '-',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: themeBlack,
                        fontFamily: AppFonts.helvetica,
                      ),
                    ),
                    const SizedBox(height: 4),
                    _subText(invoice.auctionId?.title ?? '-'),
                    const SizedBox(height: 2),
                    _subText('Invoice No: ${invoice.invoiceNumber}'),
                    const SizedBox(height: 2),
                    _subText('Date: $date'),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(height: 1, color: themeBlack.withValues(alpha: 0.1)),
          const SizedBox(height: 12),
          _amountRow('Hammer Price', _money.format(invoice.hammerPrice)),
          const SizedBox(height: 6),
          _amountRow('Total Amount', _money.format(invoice.totalAmount),
              bold: true),
          const SizedBox(height: 12),
          Row(
            children: [
              _statusChip(invoice.status),
              const Spacer(),
              SizedBox(
                height: 34,
                child: ElevatedButton.icon(
                  onPressed: invoice.invoiceUrl.isEmpty ? null : onView,
                  icon: const Icon(Icons.picture_as_pdf_rounded, size: 16),
                  label: const Text('View Invoice'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: themeBlack,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    textStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      fontFamily: AppFonts.helvetica,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _imageFallback() => Container(
    color: themeBlack.withValues(alpha: 0.06),
    child: Icon(Icons.image_outlined,
        color: themeBlack.withValues(alpha: 0.4)),
  );

  Widget _subText(String text) => Text(
    text,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: TextStyle(
      fontSize: 12,
      color: themeBlack.withValues(alpha: 0.65),
      fontFamily: AppFonts.helvetica,
    ),
  );

  Widget _amountRow(String label, String value, {bool bold = false}) {
    final weight = bold ? FontWeight.w700 : FontWeight.w400;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: TextStyle(
                fontSize: 13,
                fontWeight: weight,
                color: themeBlack.withValues(alpha: 0.75),
                fontFamily: AppFonts.helvetica)),
        Text(value,
            style: TextStyle(
                fontSize: bold ? 14 : 13,
                fontWeight: weight,
                color: themeBlack,
                fontFamily: AppFonts.helvetica)),
      ],
    );
  }

  Widget _statusChip(String status) {
    final s = status.toUpperCase();
    final color = s == 'PAID' ? Colors.green : primaryColor;
    final label = status.isEmpty
        ? '-'
        : status[0].toUpperCase() + status.substring(1).toLowerCase();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: themeBlack,
          fontFamily: AppFonts.helvetica,
        ),
      ),
    );
  }
}


