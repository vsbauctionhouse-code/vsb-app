import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/common/common_text.dart';
import '../../../../core/constant/colors.dart';
import '../../../../core/widgets/custom_shimmer.dart';

final Color sellMutedText = themeBlack.withValues(alpha: 0.65);
final Color sellBorder = themeBlack.withValues(alpha: 0.12);

String formatSellDate(DateTime? date) =>
    date == null ? '-' : DateFormat('dd MMM yyyy').format(date.toLocal());

class SellPhoto extends StatelessWidget {
  const SellPhoto({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.radius = 10,
  });

  final String url;
  final double? width;
  final double? height;
  final BoxFit fit;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        width: width,
        height: height,
        child: url.isEmpty
            ? _fallback()
            : CachedNetworkImage(
                imageUrl: url,
                fit: fit,
                placeholder: (_, __) =>
                    CustomShimmer(child: Container(color: appWhite)),
                errorWidget: (_, __, ___) => _fallback(),
              ),
      ),
    );
  }

  Widget _fallback() => Container(
        color: cardBgColor,
        alignment: Alignment.center,
        child: Icon(Icons.image_outlined,
            color: themeBlack.withValues(alpha: 0.35)),
      );
}

class SellTypeChip extends StatelessWidget {
  const SellTypeChip({super.key, required this.sellType});

  final String sellType;

  @override
  Widget build(BuildContext context) {
    return _Chip(
      color: primaryColor,
      child: CommonText(
        text: sellType,
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: themeBlack2,
      ),
    );
  }
}

class SellStatusChip extends StatelessWidget {
  const SellStatusChip({super.key, required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final isGood = status == 'Listed' || status == 'Approved';
    final isRejected = status == 'Rejected';
    final Color statusColor = isGood
        ? greenColor
        : isRejected
            ? themeRed
            : sellMutedText;
    return _Chip(
      color: isGood || isRejected
          ? statusColor.withValues(alpha: 0.15)
          : cardGrey,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isGood
                ? Icons.check_circle
                : isRejected
                    ? Icons.cancel
                    : Icons.schedule,
            size: 13,
            color: statusColor,
          ),
          const SizedBox(width: 4),
          CommonText(
            text: status,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: themeBlack2,
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.color, required this.child});

  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: child,
    );
  }
}
