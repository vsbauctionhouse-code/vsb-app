import 'package:Galleria/core/widgets/custom_buttons.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constant/colors.dart';
import '../../../core/services/navigation_service.dart';
import '../../../core/utils/provider_ref.dart';
import '../../../core/widgets/custom_appbar.dart';
import '../../../core/widgets/custom_back_buttons.dart';
import '../../../core/widgets/live_auction_itemcard.dart';
import '../../profile/cms/provider/cms_provider.dart';

class PurchaseHistory extends StatefulWidget {
  const PurchaseHistory({super.key,this.isTab = false});
  final bool isTab;

  @override
  State<PurchaseHistory> createState() => _PurchaseHistoryState();
}

class _PurchaseHistoryState extends State<PurchaseHistory> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CMSProvider>().fetchPurchaseHistory();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: appWhite,
        appBar:CustomAppBar(
            title: "Purchase History",
            onBack: () {
              if(widget.isTab){
                bottomTabsProvider().currentIndex = 0;
              }else{
                NavigationService.pop();
              }
            }
        ),
        body: Consumer<CMSProvider>(builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(
              child: CustomProgressIndicator(),
            );
          }

          if (provider.errorMessage != null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(provider.errorMessage!),
              ),
            );
          }

          if (provider.purchaseHistory.isEmpty) {
            return const Center(
              child: Text("No purchase history available"),
            );
          }

          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 12),
              child: Column(
                children: [
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: provider.purchaseHistory.length,
                    itemBuilder: (context, index) {
                      final item = provider.purchaseHistory[index];

                      return PurchaseHisCard(
                        image: item.product.productPhotos.isNotEmpty
                            ? item.product.productPhotos.first
                            : '',
                        title: item.product.productName,
                        amount: item.price.toString(),
                      );
                    },
                  ),
                ],
              ),
            ),
          );
        }));
  }
}
