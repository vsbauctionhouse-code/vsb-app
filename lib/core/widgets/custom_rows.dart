import 'package:Galleria/core/constant/app_assets.dart';
import 'package:Galleria/core/constant/app_fonts.dart';
import 'package:Galleria/core/widgets/custom_cached_image.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:provider/provider.dart';

import '../../modules/authentication/hive_local_storage/cart_item.dart';
import '../../modules/bag/provider/cart_provider.dart';
import '../constant/colors.dart';
import 'carousel_custom_cards.dart';

class PriceRowContainer extends StatelessWidget {
  final String label;
  final String amount;
  final Color? backgroundColor;
  final Color? labelColor;
  final Color? amountColor;
  final FontWeight? amountWeight;

  const PriceRowContainer({
    super.key,
    required this.label,
    required this.amount,
    this.backgroundColor,
    this.labelColor,
    this.amountColor,
    this.amountWeight,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
                fontSize: 13,
                color: themeBlack.withValues(alpha: 0.8),
                fontWeight: FontWeight.w400,
                fontFamily: AppFonts.helvetica
            ),
          ),
          Text(
            amount,
            style: TextStyle(
                fontSize: 13,
                color: themeBlack.withValues(alpha: 0.8),
                fontWeight: FontWeight.w700,
                fontFamily: AppFonts.helvetica
            ),
          ),
        ],
      ),
    );
  }
}

class HistoryRowContainer extends StatelessWidget {
  final String label;
  final String amount;

  final String? circleText;
  final String? bottomRightText;

  final Color? backgroundColor;
  final Color? labelColor;
  final Color? amountColor;
  final FontWeight? amountWeight;
  final Color? circleColor;

  const HistoryRowContainer({
    super.key,
    required this.label,
    required this.amount,
    this.circleText,
    this.bottomRightText,
    this.backgroundColor,
    this.labelColor,
    this.amountColor,
    this.amountWeight,
    this.circleColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 2),
          decoration: BoxDecoration(
            color: backgroundColor ?? Colors.grey.shade100,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  if (circleText != null)
                    Container(
                      height: 30,
                      width: 30,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: circleColor ?? Colors.black,
                      ),
                      child: Text(
                        circleText!,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600),
                      ),
                    ),
                  if (circleText != null) const SizedBox(width: 10),
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          label,
                          style: TextStyle(
                              fontSize: 13,
                              color: labelColor ?? Colors.black54,
                              fontWeight: FontWeight.w500),
                        ),
                        Text(
                          amount,
                          style: TextStyle(
                              fontSize: 13,
                              color: amountColor ?? Colors.black,
                              fontWeight: amountWeight ?? FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (bottomRightText != null) ...[
          const SizedBox(height: 4),
          Align(
            alignment: Alignment.bottomRight,
            child: Text(
              bottomRightText!,
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  fontFamily: AppFonts.timesNewRoman,
                  fontStyle: FontStyle.italic,
                  color: Colors.black54),
            ),
          ),
        ],
      ],
    );
  }
}

class SellRow extends StatelessWidget {
  final String label;

  final String? circleText;

  final Color? backgroundColor;
  final Color? labelColor;
  final Color? amountColor;
  final FontWeight? amountWeight;
  final Color? circleColor;

  const SellRow({
    super.key,
    required this.label,
    this.circleText,
    this.backgroundColor,
    this.labelColor,
    this.amountColor,
    this.amountWeight,
    this.circleColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 2),
          decoration: BoxDecoration(
            color: backgroundColor ?? Colors.grey.shade100,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  if (circleText != null)
                    Container(
                      height: 30,
                      width: 30,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: circleColor ?? Colors.black,
                      ),
                      child: Text(
                        circleText!,
                        style: const TextStyle(
                          color: themeBlack,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  if (circleText != null) const SizedBox(width: 10),
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          label,
                          style: TextStyle(
                            fontSize: 14,
                            color: labelColor ?? Colors.black54,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class InfoRowContainer extends StatelessWidget {
  final String label;
  final Color? backgroundColor;
  final Color? labelColor;
  final Color? amountColor;
  final FontWeight? amountWeight;
  final VoidCallback? onTap;

  const InfoRowContainer({
    super.key,
    required this.label,
    this.backgroundColor,
    this.labelColor,
    this.amountColor,
    this.amountWeight,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: backgroundColor ?? Colors.black,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontFamily: AppFonts.helvetica,
                color: labelColor ?? appWhite,
                fontWeight: FontWeight.w700,
              ),
            ),
            Icon(Icons.arrow_forward_ios, size: 13, color: labelColor),
          ],
        ),
      ),
    );
  }
}

class ImageRowSection extends StatefulWidget {
  final CartItem item;
  const ImageRowSection({super.key, required this.item});

  @override
  State<ImageRowSection> createState() => _ImageRowSectionState();
}

class _ImageRowSectionState extends State<ImageRowSection> {
  bool isBillingSame = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
              ),
              child: widget.item.photo.isEmpty
                  ? Image.asset(
                      AppAssets.imageNotFound,
                      height: 80,
                      width: 80,
                      fit: BoxFit.cover,
                    )
                  : CustomCachedImage(
                      imageUrl: widget.item.photo,
                      height: 80,
                      width: 80,
                      fit: BoxFit.cover,
                      // errorBuilder: (context, error, stackTrace) {
                      //   return Image.asset(
                      //     AppAssets.imageNotFound,
                      //     height: 80,
                      //     width: 80,
                      //     fit: BoxFit.cover,
                      //   );
                      // },
                    ),
            ),
            Expanded(
                child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.item.name,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),

                const Text(
                  "Black Epsom Birkin 25 Gold Hardware, 2007",
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),

                DashedDivider(color: greyColor),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    GestureDetector(
                      onTap: () async {
                        final bagBox = Hive.box<CartItem>('cartBox');

                        widget.item.delete();

                        final updatedItems = bagBox.values.toList();
                        final updatedIds =
                            updatedItems.map((e) => e.productId).toList();

                        await context.read<CartProvider>().updateCart(
                              productIds: updatedIds,
                              bagBox: bagBox,
                            );
                      },
                      child: Text(
                        "Remove",
                        style: const TextStyle(fontSize: 13, color: themeRed),
                      ),
                    ),
                  ],
                ),
                // Row(
                //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
                //   children: [
                //     const Text(
                //       "Qty. 1",
                //       style: TextStyle(
                //         fontSize: 13,
                //         fontWeight: FontWeight.w400,
                //       ),
                //     ),
                //     Text(
                //       "Remove",
                //       style: const TextStyle(
                //         fontSize: 13,
                //         color: Colors.red,
                //       ),
                //     ),
                //   ],
                // ),
              ],
            ))
          ],
        ),
      ],
    );
  }
}

class BillingContainer extends StatelessWidget {
  final List<CartItem> items;

  const BillingContainer({
    super.key,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    double totalPrice = items.fold(
      0,
      (sum, item) => sum + double.parse(item.price),
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: cardGrey,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          ...items.map((item) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      item.name,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    "${item.price} INR",
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            );
          }),

          const SizedBox(height: 8),
          // Row(
          //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
          //   children: [
          //     Text(
          //       "Taxes",
          //       style: TextStyle(
          //         fontSize: 14,
          //         color: Colors.black,
          //         fontWeight: FontWeight.w600,
          //       ),
          //     ),
          //     Text(
          //       "\$125.00",
          //       style: TextStyle(
          //         fontSize: 14,
          //         color: Colors.black,
          //         fontWeight: FontWeight.w500,
          //       ),
          //     ),
          //   ],
          // ),
          // const SizedBox(height: 4),
          // Row(
          //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
          //   children: [
          //     Text(
          //       "Shipping Cost",
          //       style: TextStyle(
          //         fontSize: 14,
          //         color: Colors.black,
          //         fontWeight: FontWeight.w600,
          //       ),
          //     ),
          //     Text(
          //       "\$125.00",
          //       style: TextStyle(
          //         fontSize: 14,
          //         color: Colors.black,
          //         fontWeight: FontWeight.w500,
          //       ),
          //     ),
          //   ],
          // ),
          const SizedBox(height: 8),
          DashedDivider(color: greyColor),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Total Amount",
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.black,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                "$totalPrice INR",
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.black,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

Widget bullet(
  String text, {
  Color? textColor,
}) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "• ",
          style: TextStyle(fontSize: 12, color: themeBlack2.withValues(alpha: 0.8),
            fontWeight: FontWeight.w400,
            fontFamily: AppFonts.helvetica,),
        ),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 12,
              height: 1.4,
              fontWeight: FontWeight.w400,
              fontFamily: AppFonts.helvetica,
              color: themeBlack2.withValues(alpha: 0.8,
            ),
          ),
          )
        ),
      ],
    ),
  );
}

class InlineEditText extends StatefulWidget {
  final String initialText;
  final ValueChanged<String>? onChanged;
  final TextStyle? textStyle;

  const InlineEditText({
    super.key,
    required this.initialText,
    this.onChanged,
    this.textStyle,
  });

  @override
  State<InlineEditText> createState() => _InlineEditTextState();
}

class _InlineEditTextState extends State<InlineEditText> {
  late TextEditingController _controller;
  bool isEditing = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialText);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _finishEditing() {
    setState(() => isEditing = false);
    widget.onChanged?.call(_controller.text);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        setState(() => isEditing = true);
      },
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Image.asset(
            AppAssets.edit,
            height: 20,
            width: 20,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: isEditing
                ? TextField(
                    controller: _controller,
                    autofocus: true,
                    style: widget.textStyle ??
                        const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                        ),
                    decoration: const InputDecoration(
                      isDense: true,
                      border: InputBorder.none,
                    ),
                    onSubmitted: (_) => _finishEditing(),
                    onEditingComplete: _finishEditing,
                  )
                : Text(
                    _controller.text,
                    style: widget.textStyle ??
                        const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                        ),
                  ),
          ),
        ],
      ),
    );
  }
}
