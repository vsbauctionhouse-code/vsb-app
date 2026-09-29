import 'dart:async';

import 'package:Galleria/core/constant/app_fonts.dart';
import 'package:Galleria/core/services/navigation_service.dart';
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
import '../../home/bottomsheet/filter_bottom_sheet.dart';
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
  final PageController _pageController = PageController();
  int selectedIndex = 0;
  int selectedDeliveryIndex = 0;
  Timer? _autoScrollTimer;
  bool _autoScrollStarted = false;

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

  void _startAutoScroll(int imageCount) {
    if (imageCount <= 1 || _autoScrollStarted) return;

    _autoScrollStarted = true;

    _autoScrollTimer = Timer.periodic(
      const Duration(seconds: 3),
          (timer) {
        if (!_pageController.hasClients) return;

        int nextIndex = selectedIndex + 1;

        if (nextIndex >= imageCount) {
          nextIndex = 0;
        }

        _pageController.animateToPage(
          nextIndex,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      },
    );
  }

  // @override
  // void initState() {
  //   super.initState();
  //   WidgetsBinding.instance.addPostFrameCallback((_) {
  //     context.read<AuctionProvider>().fetchProductDetails(widget.productId);
  //   });
  // }

  void contactInfoSheet(BuildContext context) {
    openCommonBottomSheet(
      initialSize: 0.50,
      builder: (controller) => ContactInfoSheet(
        scrollController: controller,
      ),
    );
  }

  void transportCostSheet(BuildContext context) {
    openCommonBottomSheet(
      initialSize: 0.55,
      builder: (controller) => TransportCostSheet(
        scrollController: controller,
      ),
    );
  }

  void purchaseInfoSheet(BuildContext context) {
    openCommonBottomSheet(
      initialSize: 0.65,
      builder: (controller) => PurchaseInfoSheet(
        scrollController: controller,
      ),
    );
  }

  final TextEditingController bidController = TextEditingController();

  @override
  void dispose() {
    _autoScrollTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuctionProvider>(builder: (context, provider, _) {
      final isLoading = provider.isProductDetailsLoading(widget.productId);
      final error = provider.getProductDetailsError(widget.productId);
      final product = provider.getProductDetails(widget.productId);
      final images = product?.productPhotos ?? [];
      if (images.length > 1 && !_autoScrollStarted) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            _startAutoScroll(images.length);
          }
        });
      }
      return Scaffold(
        backgroundColor: appWhite,
        appBar: const CustomAppBar(
          title: "Item Details"),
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
                                          SizedBox(
                                            height: 180,
                                            width: double.infinity,
                                            child: PageView.builder(
                                              controller: _pageController,
                                              itemCount: images.length,

                                              onPageChanged: (index) {
                                                setState(() {
                                                  selectedIndex = index;
                                                });
                                              },

                                              itemBuilder: (context, index) {
                                                return GestureDetector(
                                                  onTap: () {
                                                    _showImagePreview(context, images, index,);
                                                  },
                                                  child: CustomCachedImage(
                                                    imageUrl: images[index],
                                                    borderRadius: 12,
                                                    height: 180,
                                                    width: double.infinity,
                                                    fit: BoxFit.cover,
                                                  ),
                                                );
                                              },
                                            ),
                                          ),

                                          const HeightGap(gap: 0.010),

                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: List.generate(
                                              images.length,
                                                  (index) => AnimatedContainer(
                                                duration: const Duration(milliseconds: 250),
                                                margin: const EdgeInsets.symmetric(
                                                  horizontal: 3,
                                                ),
                                                height: 6,
                                                width: selectedIndex == index ? 18 : 6,
                                                decoration: BoxDecoration(
                                                  color: selectedIndex == index
                                                      ? primaryColor
                                                      : Colors.grey.shade400,
                                                  borderRadius: BorderRadius.circular(10),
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
                                        itemCount: images.length > 4 ? 4 : images.length,
                                        itemBuilder: (context, index) {
                                          final bool isLast =
                                              index == 3 && images.length > 4;

                                          final bool isSelected = selectedIndex == index;

                                          return GestureDetector(
                                            onTap: () {
                                              if (!isLast) {
                                                _pageController.animateToPage(
                                                  index,
                                                  duration: const Duration(
                                                    milliseconds: 300,
                                                  ),
                                                  curve: Curves.easeInOut,
                                                );
                                              }
                                            },

                                            child: Padding(
                                              padding: const EdgeInsets.only(
                                                bottom: 6,
                                              ),
                                              child: Stack(
                                                children: [
                                                  Container(
                                                    decoration: BoxDecoration(
                                                      borderRadius:
                                                      BorderRadius.circular(5),
                                                      border: isSelected
                                                          ? Border.all(
                                                        color: primaryColor,
                                                        width: 1,
                                                      )
                                                          : null,
                                                    ),
                                                    child: CustomCachedImage(
                                                      imageUrl: images[index],
                                                      borderRadius: 8,
                                                      height: 40,
                                                      width: 40,
                                                      fit: BoxFit.cover,
                                                    ),
                                                  ),

                                                  if (isLast)
                                                    Container(
                                                      height: 40,
                                                      width: 40,
                                                      decoration: BoxDecoration(
                                                        color: Colors.black.withValues(
                                                          alpha: 0.6,
                                                        ),
                                                        borderRadius:
                                                        BorderRadius.circular(8),
                                                      ),
                                                      child: Center(
                                                        child: Text(
                                                          "+${images.length - 4}",
                                                          style: const TextStyle(
                                                            color: Colors.white,
                                                            fontWeight: FontWeight.bold,
                                                          ),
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
                              // SizedBox(
                              //   height: 200,
                              //   child: Row(
                              //     children: [
                              //       Expanded(
                              //         child: Column(
                              //           children: [
                              //             CustomCachedImage(
                              //               imageUrl: images[selectedIndex],
                              //               borderRadius: 12,
                              //               height: 180, width: double.infinity,
                              //               fit: BoxFit.cover,
                              //             ),
                              //             const HeightGap(gap: 0.010),
                              //
                              //             Row(
                              //               mainAxisAlignment:
                              //                   MainAxisAlignment.center,
                              //               children: List.generate(
                              //                 images.length,
                              //                 (index) => Container(
                              //                   margin:
                              //                       const EdgeInsets.symmetric(
                              //                           horizontal: 3),
                              //                   height: 6,
                              //                   width: selectedIndex == index
                              //                       ? 18
                              //                       : 6,
                              //                   decoration: BoxDecoration(
                              //                     color: selectedIndex == index
                              //                         ? primaryColor
                              //                         : Colors.grey.shade400,
                              //                     borderRadius:
                              //                         BorderRadius.circular(10),
                              //                   ),
                              //                 ),
                              //               ),
                              //             ),
                              //           ],
                              //         ),
                              //       ),
                              //       const SizedBox(width: 8),
                              //       SizedBox(
                              //         width: 50,
                              //         child: ListView.builder(
                              //           itemCount: images.length > 4
                              //               ? 4
                              //               : images.length,
                              //           itemBuilder: (context, index) {
                              //             final bool isLast =
                              //                 index == 3 && images.length > 4;
                              //
                              //             return GestureDetector(
                              //               onTap: () {
                              //                 if (!isLast) {
                              //                   setState(() =>
                              //                       selectedIndex = index);
                              //                 }
                              //               },
                              //               child: Padding(
                              //                 padding: const EdgeInsets.only(
                              //                     bottom: 6),
                              //                 child: Stack(
                              //                   children: [
                              //                     CustomCachedImage(
                              //                       imageUrl: images[index],
                              //                       borderRadius: 8,
                              //                       height: 40,
                              //                       width: 40,
                              //                       fit: BoxFit.cover,
                              //                     ),
                              //
                              //                     /// +5 OVERLAY
                              //                     if (isLast)
                              //                       Container(
                              //                         height: 40,
                              //                         width: 40,
                              //                         decoration: BoxDecoration(
                              //                           color: Colors.black
                              //                               .withValues(
                              //                                   alpha: 0.6),
                              //                           borderRadius:
                              //                               BorderRadius
                              //                                   .circular(8),
                              //                         ),
                              //                         child: Center(
                              //                           child: Text(
                              //                             "+${images.length - 4}",
                              //                             style: const TextStyle(
                              //                                 color:
                              //                                     Colors.white,
                              //                                 fontWeight:
                              //                                     FontWeight
                              //                                         .bold),
                              //                           ),
                              //                         ),
                              //                       ),
                              //                   ],
                              //                 ),
                              //               ),
                              //             );
                              //           },
                              //         ),
                              //       ),
                              //     ],
                              //   ),
                              // ),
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
                                          fontWeight: FontWeight.w600,
                                          fontFamily: AppFonts.timesNewRoman
                                      ),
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
                              InfoCard(sellerName: product.sellerInfo?.sellerName ?? "Unknown Seller",
                                sellerMobile: product.sellerInfo?.sellerMobile ?? "No mobile",
                                sellerEmail: product.sellerInfo?.sellerEmail ?? "No email",
                                sellerImage: product.sellerInfo?.sellerPhoto ?? "Unknown Seller",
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
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12,vertical: 10),
            child: AppButton(
              text: !widget.isActive
                  ? "Unavailable"
                  : isAdded
                  ? "Go to Bag"
                  : "Buy Now",
              height: 40,
              backgroundColor: widget.isActive ? primaryColor : Colors.grey,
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

                  NavigationService.push(const YourBag());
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


  void _showImagePreview(
      BuildContext context,
      List<String> images,
      int initialIndex,
      ) {
    showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.65),
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.white,
          elevation: 0,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 80,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          clipBehavior: Clip.antiAlias,
          child: _ImageZoomViewer(
            images: images,
            initialIndex: initialIndex,
          ),
        );
      },
    );
  }
}

class _ImageZoomViewer extends StatefulWidget {
  final List<String> images;
  final int initialIndex;

  const _ImageZoomViewer({
    required this.images,
    required this.initialIndex,
  });

  @override
  State<_ImageZoomViewer> createState() => _ImageZoomViewerState();
}

class _ImageZoomViewerState extends State<_ImageZoomViewer> {
  late PageController _pageController;

  int _currentIndex = 0;

  final Map<int, TransformationController>
  _controllers = {};

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(
      initialPage: widget.initialIndex,
    );
  }

  TransformationController _getController(int index) {
    return _controllers.putIfAbsent(
      index, () => TransformationController(),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();

    for (final controller in _controllers.values) {
      controller.dispose();
    }

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.65,
      width: double.infinity,
      child: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            itemCount: widget.images.length,
            onPageChanged: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
            itemBuilder: (context, index) {
              final controller =
              _getController(index);

              return InteractiveViewer(
                transformationController: controller,

                minScale: 1.0,
                maxScale: 4.0,

                panEnabled: true,
                scaleEnabled: true,

                // boundaryMargin: const EdgeInsets.all(50),

                clipBehavior: Clip.none,

                child: CustomCachedImage(
                  imageUrl: widget.images[index],
                  width: double.infinity,
                  height: double.infinity,
                  fit: BoxFit.contain,
                ),
              );
            },
          ),

          Positioned(
            top: 12,
            right: 12,
            child: GestureDetector(
              onTap: () {
                NavigationService.pop();
              },
              child: Container(
                height: 30,
                width: 30,
                decoration: BoxDecoration(
                  color: Colors.black.withValues(
                    alpha: 0.55,
                  ),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.close,
                  color: Colors.white,
                  size: 22,
                ),
              ),
            ),
          ),

          if (widget.images.length > 1)
            Positioned(
              top: 15,
              left: 15,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(
                    alpha: 0.55,
                  ),
                  borderRadius:
                  BorderRadius.circular(20),
                ),
                child: Text(
                  '${_currentIndex + 1}/${widget.images.length}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),

          if (widget.images.length > 1)
            Positioned(
              bottom: 15,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment:
                MainAxisAlignment.center,
                children: List.generate(
                  widget.images.length,
                      (index) {
                    return AnimatedContainer(
                      duration:
                      const Duration(milliseconds: 250),
                      margin:
                      const EdgeInsets.symmetric(
                        horizontal: 3,
                      ),
                      height: 6,
                      width: _currentIndex == index
                          ? 18
                          : 6,
                      decoration: BoxDecoration(
                        color: _currentIndex == index
                            ? primaryColor
                            : Colors.grey.shade400,
                        borderRadius:
                        BorderRadius.circular(10),
                      ),
                    );
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}