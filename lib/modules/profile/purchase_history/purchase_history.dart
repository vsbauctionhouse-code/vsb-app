import 'package:Galleria/core/common/toaster.dart';
import 'package:Galleria/core/utils/run_after_build.dart';
import 'package:Galleria/core/widgets/custom_buttons.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/common/custom_tab_bar.dart';
import '../../../core/constant/colors.dart';
import '../../../core/services/navigation_service.dart';
import '../../../core/utils/provider_ref.dart';
import '../../../core/widgets/custom_appbar.dart';
import '../../../core/widgets/live_auction_itemcard.dart';
import 'package:Galleria/modules/profile/cms/provider/cms_provider.dart';
import 'package:Galleria/modules/profile/cms/model/invoice_history_model.dart';
import 'package:Galleria/modules/profile/cms/model/purchase_history_model.dart';
import 'invoice_pdf_screen.dart';

class PurchaseHistory extends StatefulWidget {
  const PurchaseHistory({super.key, this.isTab = false});

  final bool isTab;

  @override
  State<PurchaseHistory> createState() => _PurchaseHistoryState();
}

class _PurchaseHistoryState extends State<PurchaseHistory>
    with SingleTickerProviderStateMixin {

  late TabController _tabController;

  @override
  void initState() {
    super.initState();

    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (_tabController.indexIsChanging) return;
      setState(() {});
      _fetchForCurrentTab();
    });

    runAfterBuild(() async => _fetchForCurrentTab());

    // _tabController = TabController(length: 2, vsync: this);
    // runAfterBuild(()async { await cmsProvider().fetchPurchaseHistory(type: 'PURCHASE_HISTORY');});

  }

  Future<void> _fetchForCurrentTab() {
    final type = _tabController.index == 0 ? 'PURCHASE_HISTORY' : 'INVOICE_HISTORY';
    return cmsProvider().fetchPurchaseHistory(type: type);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appWhite,
      appBar: CustomAppBar(
        title: "Purchase History",
        onBack: () {
          if (widget.isTab) {
            bottomTabsProvider().currentIndex = 0;
          } else {
            NavigationService.pop();
          }
        },
      ),

      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),

          CustomTabBar(
            controller: _tabController,
            tabs: const [
              "Purchase History",
              "Invoice History",
            ],
            onTabTap: (index) {
              setState(() {});
            },
          ),

          Expanded(
            child: _tabController.index == 0
                ? _buildPurchaseHistory()
                : _buildInvoiceHistory(),
          ),
        ],
      ),
    );
  }

  Widget _buildPurchaseHistory() {
    final provider = context.watch<CMSProvider>();
    return _historyTab<PurchaseHistoryItem>(
      type: 'PURCHASE_HISTORY',
      items: provider.purchaseHistory,
      emptyText: "No purchase history available",
      padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 12),
      separator: const SizedBox.shrink(),
      itemBuilder: (item) => PurchaseHisCard(
        image: item.product.productPhotos.isNotEmpty
            ? item.product.productPhotos.first
            : '',
        title: item.product.productName,
        amount: item.price.toString(),
      ),
    );
  }

  Widget _buildInvoiceHistory() {
    final provider = context.watch<CMSProvider>();
    return _historyTab<InvoiceHistoryData>(
      type: 'INVOICE_HISTORY',
      items: provider.invoiceHistory,
      emptyText: "No invoice history available",
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
      separator: const SizedBox(height: 12),
      itemBuilder: (item) => InvoiceCard(
        invoice: item,
        onView: () => _openInvoice(item.invoiceUrl, invoiceNumber: item.invoiceNumber),
      ),
    );
  }


  // Widget _buildPurchaseHistory() {
  //   return Consumer<CMSProvider>(
  //     builder: (context, provider, _) {
  //
  //       if (provider.isLoading) {
  //         return const Center(
  //           child: CustomProgressIndicator(),
  //         );
  //       }
  //
  //       if (provider.errorMessage != null) {
  //         return Center(
  //           child: Padding(
  //             padding: const EdgeInsets.all(20),
  //             child: Text(provider.errorMessage!),
  //           ),
  //         );
  //       }
  //
  //       if (provider.purchaseHistory.isEmpty) {
  //         return const Center(
  //           child: Text("No purchase history available"),
  //         );
  //       }
  //
  //       return SingleChildScrollView(
  //         child: Padding(
  //           padding: const EdgeInsets.symmetric(
  //             vertical: 2,
  //             horizontal: 12,
  //           ),
  //           child: Column(
  //             children: [
  //               ListView.builder(
  //                 shrinkWrap: true,
  //                 physics: const NeverScrollableScrollPhysics(),
  //                 itemCount: provider.purchaseHistory.length,
  //                 itemBuilder: (context, index) {
  //                   final item = provider.purchaseHistory[index];
  //
  //                   return PurchaseHisCard(
  //                     image: item.product.productPhotos.isNotEmpty
  //                         ? item.product.productPhotos.first
  //                         : '',
  //                     title: item.product.productName,
  //                     amount: item.price.toString(),
  //                   );
  //                 },
  //               ),
  //             ],
  //           ),
  //         ),
  //       );
  //     },
  //   );
  // }
  //
  // Widget _buildInvoiceHistory() {
  //   return Consumer<CMSProvider>(
  //     builder: (context, provider, _) {
  //       if (provider.isLoading) {
  //         return const Center(child: CustomProgressIndicator());
  //       }
  //
  //       if (provider.errorMessage != null) {
  //         return Center(
  //           child: Padding(
  //             padding: const EdgeInsets.all(20),
  //             child: Text(provider.errorMessage!, textAlign: TextAlign.center),
  //           ),
  //         );
  //       }
  //
  //       if (provider.invoiceHistory.isEmpty) {
  //         return const Center(child: Text("No invoice history available"));
  //       }
  //
  //       return RefreshIndicator(
  //         color: primaryColor,
  //         onRefresh: () => provider.fetchPurchaseHistory(type: 'INVOICE_HISTORY'),
  //         child: ListView.separated(
  //           physics: const AlwaysScrollableScrollPhysics(),
  //           padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
  //           itemCount: provider.invoiceHistory.length,
  //           separatorBuilder: (_, __) => const SizedBox(height: 12),
  //           itemBuilder: (context, index) {
  //             final item = provider.invoiceHistory[index];
  //             return InvoiceCard(
  //               invoice: item,
  //               onView: () => _openInvoice(item.invoiceUrl, invoiceNumber: item.invoiceNumber),
  //             );
  //           },
  //         ),
  //       );
  //     },
  //   );
  // }

  void _openInvoice(String url, {String? invoiceNumber}) {
    if (url.isEmpty) {
      _showMsg('Invoice not available');
      return;
    }
    NavigationService.push(
      InvoicePdfScreen(url: url, title: invoiceNumber ?? 'Invoice'),
    );
  }

  Widget _historyTab<T>({
    required String type,
    required List<T> items,
    required String emptyText,
    required EdgeInsets padding,
    required Widget Function(T item) itemBuilder,
    required Widget separator,
  }) {
    return Consumer<CMSProvider>(
      builder: (context, provider, _) {
        final loaded = provider.isHistoryLoaded(type);
        final error = provider.historyError(type);

        if (!loaded && error == null) {
          return const Center(child: CustomProgressIndicator());
        }

        Widget scrollable(List<Widget> children) => ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: padding,
          children: children,
        );

        Widget body;
        if (!loaded && error != null) {
          body = scrollable([
            const SizedBox(height: 120),
            Center(child: Text(error, textAlign: TextAlign.center)),
            Center(
              child: TextButton(
                onPressed: () =>
                    provider.fetchPurchaseHistory(type: type, force: true),
                child: const Text('Retry'),
              ),
            ),
          ]);
        } else if (items.isEmpty) {
          body = scrollable([
            const SizedBox(height: 120),
            Center(child: Text(emptyText)),
          ]);
        } else {
          body = ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: padding,
            itemCount: items.length,
            separatorBuilder: (_, __) => separator,
            itemBuilder: (_, i) => itemBuilder(items[i]),
          );
        }

        return RefreshIndicator(
          color: primaryColor,
          backgroundColor: appWhite,
          onRefresh: () => provider.fetchPurchaseHistory(type: type, force: true),
          child: body,
        );
      },
    );
  }

  void _showMsg(String msg) {
    if (!mounted) return;
    ToastUtil.showToast(msg);
  }
}
