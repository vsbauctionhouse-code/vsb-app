import 'package:Galleria/modules/bag/your_bag/your_bag.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shimmer/shimmer.dart';

import '../../../core/common/dimensions.dart';
import '../../../core/common/navigation.dart';
import '../../../core/constant/colors.dart';
import '../../../core/widgets/carousel_custom_cards.dart';
import '../../../core/widgets/custom_appbar.dart';
import '../../../core/widgets/custom_buttons.dart';
import '../../../core/widgets/custom_cached_image.dart';
import '../../../core/widgets/custom_rows.dart';
import '../../../core/widgets/filter_bottom_sheet.dart';
import '../../auctions/provider/auction_provider.dart';
import '../../authentication/hive_local_storage/cart_item.dart';

class BuyDetailPage extends StatefulWidget {
  final String productId;
  final String price;
  final bool isActive;

  const BuyDetailPage(
      {super.key,
      required this.productId,
      required this.price,
      required this.isActive});

  @override
  State<BuyDetailPage> createState() => _BuyDetailPageState();
}

class _BuyDetailPageState extends State<BuyDetailPage> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      context.read<AuctionProvider>().fetchProductDetails(widget.productId);

      final prefs = await SharedPreferences.getInstance();
      final savedIndex = prefs.getInt("delivery_option");

      if (savedIndex != null) {
        setState(() {
          selectedDeliveryIndex = savedIndex;
        });
      }
    });
  }

  // @override
  // void initState() {
  //   super.initState();
  //   WidgetsBinding.instance.addPostFrameCallback((_) {
  //     context.read<AuctionProvider>().fetchProductDetails(widget.productId);
  //   });
  // }
  int selectedIndex = 0;

  int selectedDeliveryIndex = 0; // pickup default

  void contactInfoSheet(BuildContext context) {
    openCommonBottomSheet(
      context: context,
      initialSize: 0.50,
      builder: (controller) => ContactInfoSheet(
        scrollController: controller,
      ),
    );
  }

  void transportCostSheet(BuildContext context) {
    openCommonBottomSheet(
      context: context,
      initialSize: 0.55,
      builder: (controller) => TransportCostSheet(
        scrollController: controller,
      ),
    );
  }

  void purchaseInfoSheet(BuildContext context) {
    openCommonBottomSheet(
      context: context,
      initialSize: 0.65,
      builder: (controller) => PurchaseInfoSheet(
        scrollController: controller,
      ),
    );
  }

  final TextEditingController bidController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Consumer<AuctionProvider>(builder: (context, provider, _) {
      final isLoading = provider.isProductDetailsLoading(widget.productId);
      final error = provider.getProductDetailsError(widget.productId);
      final product = provider.getProductDetails(widget.productId);

      final images = product?.productPhotos ?? [];
      return Scaffold(
        backgroundColor: appWhite,
        appBar: const CustomAppBar(
          title: "Item Details",
        ),
        body: error != null
            ? Center(child: Text(error))
            : (isLoading && product == null)
                ? _buildShimmer()
                : product == null
                    ? const Center(
                        child: Text("No product details found"),
                      )
                    : SingleChildScrollView(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              vertical: 4.0, horizontal: 8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                height: 200,
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        children: [
                                          CustomCachedImage(
                                            imageUrl: images[selectedIndex],
                                            borderRadius: 12,
                                            height: 180, width: double.infinity,
                                            fit: BoxFit.cover,
                                            // errorBuilder: (_, e, __) =>
                                            // const Icon(Icons.image),
                                          ),
                                          const HeightGap(gap: 0.010),

                                          /// DOT INDICATOR
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: List.generate(
                                              images.length,
                                              (index) => Container(
                                                margin:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 3),
                                                height: 6,
                                                width: selectedIndex == index
                                                    ? 18
                                                    : 6,
                                                decoration: BoxDecoration(
                                                  color: selectedIndex == index
                                                      ? Colors.black
                                                      : Colors.grey.shade400,
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    SizedBox(
                                      width: 50,
                                      child: ListView.builder(
                                        itemCount: images.length > 4
                                            ? 4
                                            : images.length,
                                        itemBuilder: (context, index) {
                                          final bool isLast =
                                              index == 3 && images.length > 4;

                                          return GestureDetector(
                                            onTap: () {
                                              if (!isLast) {
                                                setState(() =>
                                                    selectedIndex = index);
                                              }
                                            },
                                            child: Padding(
                                              padding: const EdgeInsets.only(
                                                  bottom: 6),
                                              child: Stack(
                                                children: [
                                                  CustomCachedImage(
                                                    imageUrl: images[index],
                                                    borderRadius: 8,
                                                    height: 40,
                                                    width: 40,
                                                    fit: BoxFit.cover,
                                                  ),

                                                  /// +5 OVERLAY
                                                  if (isLast)
                                                    Container(
                                                      height: 40,
                                                      width: 40,
                                                      decoration: BoxDecoration(
                                                        color: Colors.black
                                                            .withValues(
                                                                alpha: 0.6),
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(8),
                                                      ),
                                                      child: Center(
                                                        child: Text(
                                                          "+${images.length - 4}",
                                                          style: const TextStyle(
                                                              color:
                                                                  Colors.white,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold),
                                                        ),
                                                      ),
                                                    ),
                                                ],
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      product.productName,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                ],
                              ),
                              const HeightGap(gap: 0.010),
                              Html(
                                data: product.productDescription, // ?? "",
                              ),
                              const HeightGap(gap: 0.010),
                              InfoRowContainer(
                                label: "What will the transport cost?",
                                onTap: () {
                                  transportCostSheet(context);
                                },
                              ),
                              const HeightGap(gap: 0.010),
                              InfoRowContainer(
                                label: "Purchasing info",
                                onTap: () {
                                  purchaseInfoSheet(context);
                                },
                              ),
                              const HeightGap(gap: 0.010),
                              InfoRowContainer(
                                label: "Contact Info",
                                onTap: () {
                                  contactInfoSheet(context);
                                },
                              ),
                              const HeightGap(gap: 0.020),
                              InfoCard(
                                sellerName: product.sellerInfo?.sellerName ??
                                    "Unknown Seller",
                                sellerMobile:
                                    product.sellerInfo?.sellerMobile ??
                                        "No mobile",
                                sellerEmail: product.sellerInfo?.sellerEmail ??
                                    "No email",
                                sellerImage: product.sellerInfo?.sellerPhoto ??
                                    "Unknown Seller",
                              ),
                              const HeightGap(gap: 0.010),
                              DeliveryOptionSection(
                                selectedIndex: selectedDeliveryIndex,
                                onChanged: (index) async {
                                  setState(() {
                                    selectedDeliveryIndex = index;
                                  });

                                  final prefs =
                                      await SharedPreferences.getInstance();
                                  await prefs.setInt("delivery_option", index);
                                },
                              ),
                              const HeightGap(gap: 0.030),
                            ],
                          ),
                        ),
                      ),
        bottomNavigationBar: _bottomPriceBar(product),
      );
    });
  }

  Widget _bottomPriceBar(product) {
    final box = Hive.box<CartItem>('cartBox');

    return ValueListenableBuilder(
      valueListenable: box.listenable(),
      builder: (context, Box<CartItem> box, _) {
        bool isAdded =
            box.values.any((item) => item.productId == widget.productId);

        return SafeArea(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: appWhite,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 8,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: AppButton(
              text: !widget.isActive
                  ? "Unavailable"
                  : isAdded
                      ? "Go to Bag"
                      : "Buy Now",
              height: 40,
              backgroundColor: widget.isActive ? themeBlack : Colors.grey,
              onTap: (!widget.isActive)
                  ? null
                  : () {
                      if (!isAdded) {
                        box.add(
                          CartItem(
                            productId: widget.productId,
                            name: product.productName,
                            price: widget.price,
                            photo: product.productPhotos.first,
                            deliveryType: selectedDeliveryIndex == 0
                                ? "pickup"
                                : selectedDeliveryIndex == 1
                                    ? "delivery"
                                    : null,
                          ),
                        );
                      } else {
                        changeScreen(context, const YourBag());
                      }
                    },
            ),
          ),
        );
      },
    );
  }

  Widget _buildShimmer() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image shimmer
          Shimmer.fromColors(
            baseColor: Colors.grey.shade300,
            highlightColor: Colors.grey.shade100,
            child: Container(
              height: 220,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Title shimmer
          Shimmer.fromColors(
            baseColor: Colors.grey.shade300,
            highlightColor: Colors.grey.shade100,
            child: Container(
              height: 20,
              width: 200,
              color: Colors.white,
            ),
          ),

          const SizedBox(height: 10),

          // Price shimmer
          Shimmer.fromColors(
            baseColor: Colors.grey.shade300,
            highlightColor: Colors.grey.shade100,
            child: Container(
              height: 18,
              width: 120,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
