import 'package:Galleria/core/services/navigation_service.dart';
import 'package:flutter/material.dart';

import '../../../core/constant/colors.dart';
import 'filter_bottom_sheet.dart';

void openFilterBottomSheet({String? auctionId,bool isLiveAuction = false}) {
  showModalBottomSheet(
    context: NavigationService.context!,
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
              color: appWhite,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: FilterBottomSheet(
                scrollController: scrollController,
                isLiveAuction: isLiveAuction,
                auctionId: auctionId,
            ),
          );
        },
      );
    },
  );
}