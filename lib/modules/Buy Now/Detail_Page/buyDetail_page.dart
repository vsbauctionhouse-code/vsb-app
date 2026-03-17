import 'package:Galleria/modules/Bag/Your%20Bag/your_bag.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:hive/hive.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import '../../../core/common/dimensions.dart';
import '../../../core/common/navigation.dart';
import '../../../core/constant/colors.dart';
import '../../../core/widgets/Filter_BottomSheet.dart';
import '../../../core/widgets/carousal_custom_cards widget.dart';
import '../../../core/widgets/custom_appbar.dart';
import '../../../core/widgets/custom_buttons.dart';
import '../../../core/widgets/custom_rows.dart';
import '../../Auctions/provider/auction_provider.dart';
import '../../Authentication/cart_item.dart';

class BuyDetailPage extends StatefulWidget {
  final String productId; final String price;
  const BuyDetailPage({super.key,required this.productId,required this.price});

  @override
  State<BuyDetailPage> createState() => _BuyDetailPageState();
}

class _BuyDetailPageState extends State<BuyDetailPage> {

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuctionProvider>().fetchProductDetails(widget.productId);
    });

  }
  int selectedIndex = 0;
  void contactInfoSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return DraggableScrollableSheet(
          initialChildSize: 0.50,
          minChildSize: 0.5,
          maxChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: ContactInfoSheet(scrollController: scrollController),
            );
          },
        );
      },
    );
  }
  void transportCostSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return DraggableScrollableSheet(
          initialChildSize: 0.55,
          minChildSize: 0.5,
          maxChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: TransportCostSheet(scrollController: scrollController),
            );
          },
        );
      },
    );
  }
  void purchaseInfoSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return DraggableScrollableSheet(
          initialChildSize: 0.65,
          minChildSize: 0.5,
          maxChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: PurchaseInfoSheet(scrollController: scrollController),
            );
          },
        );
      },
    );
  }

  final TextEditingController bidController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Consumer<AuctionProvider>(
        builder: (context, provider, _) {
          final isLoading = provider.isProductDetailsLoading(widget.productId);
          final error = provider.getProductDetailsError(widget.productId);
          final product = provider.getProductDetails(widget.productId);

          final images = product?.productPhotos ?? [];
          return Scaffold(
            backgroundColor: appWhite,
            appBar: const CustomAppBar(
              title: "Item Details",
            ),
            body:  error != null
                ? Center(child: Text(error))
                : (isLoading && product == null)
                ? _buildShimmer()
                : product == null
                ? const Center(
              child: Text("No product details found"),
            ) : SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 8),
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
                                ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: Image.network(
                                      images[selectedIndex],
                                      height: 180, width: double.infinity,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, _, _) =>
                                      const Icon(Icons.image),
                                    ),
                                  ),
                                const HeightGap(gap: 0.010),
                                /// DOT INDICATOR
                                Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: List.generate(
                                      images.length,
                                          (index) => Container(
                                        margin: const EdgeInsets.symmetric(horizontal: 3),
                                        height: 6,
                                        width: selectedIndex == index ? 18 : 6,
                                        decoration: BoxDecoration(
                                          color: selectedIndex == index
                                              ? Colors.black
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
                                  final bool isLast = index == 3 && images.length > 4;

                                  return GestureDetector(
                                    onTap: () {
                                      if (!isLast) {
                                        setState(() => selectedIndex = index);
                                      }
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.only(bottom: 6),
                                      child: Stack(
                                        children: [
                                          ClipRRect(
                                            borderRadius: BorderRadius.circular(8),
                                            child: Image.network(
                                              images[index],
                                              height: 40, width: 40,
                                              fit: BoxFit.cover,
                                            ),
                                          ),
                                          /// +5 OVERLAY
                                          if (isLast)
                                            Container(
                                              height: 40,
                                              width: 40,
                                              decoration: BoxDecoration(
                                                color: Colors.black.withValues(alpha: 0.6),
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              child: Center(
                                                child: Text(
                                                  "+${images.length - 4}",
                                                  style: const TextStyle(
                                                      color: Colors.white,fontWeight: FontWeight.bold),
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
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            product.productName,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 16,fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                    const HeightGap(gap: 0.010),
                    Html(
                      data: product.productDescription,// ?? "",
                    ),
                    // const Text(
                      //   "14K gold, lever escapement, circa 1907. Weight 155 \nCase no. 93154, Movement no. 15658278.",
                      //   style: TextStyle(
                      //     fontSize: 13,
                      //     color: Colors.black87,
                      //   ),
                      // ),
                      // const HeightGap(gap: 0.010),
                      // const Text(
                      //   "Wear due to age and use. The movement is running at the time of cataloguing, Bukowskis does not  guarantee the future function of the movement. Please note that the  movement has not been tested for timekeeping accuracy and may need a  service at the buyer's expense. Watches have been opened to examine  movements therefore no warranties are made that the watches are  water-resistant. Potential buyers should inspect each watch to satisfy  themselves as to condition. For more information, please read our  Conditions of Purchase.",
                      //   style: TextStyle(
                      //     fontSize: 13,
                      //     color: Colors.black87,
                      //   ),
                      // ),
                      // const HeightGap(gap: 0.010),
                      // bullet("Wear due to age and use.",),
                      // bullet(
                      //     "The movement is running at the time of cataloguing, Bukowskis does not  guarantee the future function of the movement. "),
                      // bullet(
                      //     "Please note that the  movement has not been tested for timekeeping accuracy and may need a  service at the buyer's expense. "),
                      // bullet(
                      //     "Watches have been opened to examine  movements therefore no warranties are made that the watches are  water-resistant. "),
                      // bullet(
                      //     "Potential buyers should inspect each watch to satisfy  themselves as to condition. For more information, please read our  Conditions of Purchase."),
                    const HeightGap(gap: 0.010),
                    InfoRowContainer(
                      label: "What will the transport cost?", onTap: () {
                        transportCostSheet(context);
                        },),
                    const HeightGap(gap: 0.010),
                    InfoRowContainer(label: "Purchasing info", onTap: () {
                      purchaseInfoSheet(context);
                      },),
                    const HeightGap(gap: 0.010),
                    InfoRowContainer(label: "Contact Info", onTap: () {
                      contactInfoSheet(context);
                      },),
                    const HeightGap(gap: 0.020),
                    InfoCard(
                      sellerName: product.sellerInfo.sellerName,
                      sellerMobile: product.sellerInfo.sellerMobile,
                      sellerEmail: product.sellerInfo.sellerEmail,
                      sellerImage: product.sellerInfo.sellerPhoto,
                    ),
                    const HeightGap(gap: 0.010),
                    DeliveryOptionSection(),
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

    // check if product already exists
    bool isAdded = box.values.any(
            (item) => item.productId == widget.productId);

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
          text: isAdded ? "Go to Bag" : "Buy Now",
          height: 40,
          backgroundColor: themeBlack,
          onTap: () {
            if (!isAdded) {
              box.add(
                CartItem(
                  productId: widget.productId,
                  name: product.productName,
                  price: widget.price,
                  photo: product.productPhotos.first,
                ),
              );
              setState(() {});
            } else {
              changeScreen(context, const YourBag());
            }
          },
        ),
      ),
    );
  }

  Widget _buildShimmer() {
    return SingleChildScrollView(
      padding:
      const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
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

