import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import '../../../core/common/dimensions.dart';
import '../../../core/common/toaster.dart';
import '../../../core/constant/app_assets.dart';
import '../../../core/constant/colors.dart';
import '../../../core/widgets/carousal_custom_cards widget.dart';
import '../../../core/widgets/custom_appbar.dart';
import '../../../core/widgets/custom_buttons.dart';
import '../../../core/widgets/custom_rows.dart';
import '../../Authentication/cart_item.dart';
import '../../Buy Now/provider/buyNow_provider.dart';
import '../../Profile/Address Book/provider/address_provider.dart';

class YourBag extends StatefulWidget {
  const YourBag({super.key});

  @override
  State<YourBag> createState() => _YourBagState();
}

class _YourBagState extends State<YourBag> {

  final Box<CartItem> bagBox = Hive.box<CartItem>('cartBox');

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AddressProvider>().fetchUserAddresses();
    });
  }

  @override
  Widget build(BuildContext context) {

    double totalPrice = bagBox.values.fold(
      0,
          (sum, item) => sum + double.parse(item.price),
    );

    final addressProvider = context.watch<AddressProvider>();
    final selectedAddressId = addressProvider.selectedAddress?.id;

    return Scaffold(
      backgroundColor: appWhite,
      appBar: const CustomAppBar(
        title: "Your Bag",
      ),
      body: SingleChildScrollView(
        physics: NeverScrollableScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12.0,horizontal: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const HeightGap(gap: 0.010),
              ShippingAddSection(),
               // Text("Selected Address ID: $selectedAddressId"),// address Id
              const HeightGap(gap: 0.010),
              ValueListenableBuilder(
                valueListenable: Hive.box<CartItem>('cartBox').listenable(),
                builder: (context, Box<CartItem> box, _) {
                  if(box.values.isEmpty){
                    return const Center(child: Text("Your bag is empty"));
                  }

                  final items = box.values.toList();

                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: items.length,
                    itemBuilder: (context,index){

                      final item = items[index];

                      return ImageRowSection(
                        item: item,
                      );
                    },
                  );
                },
              ),
              const HeightGap(gap: 0.020),
              BillingContainer(
                items: bagBox.values.toList(),
              ),

              const HeightGap(gap: 0.020),
              Text(
                "Have any questions?",
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.black,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const HeightGap(gap: 0.0030),
              Text(
                "It has survived not  only five centuries, but also the leap into electronic typesetting,  remaining essentially unchanged. ",
                style: TextStyle(fontSize: 13,color: Colors.black,fontWeight: FontWeight.w400),
              ),
              const HeightGap(gap: 0.010),
              Row(
                children: [
                  Image.asset(
                    AppAssets.call,
                    height: 20,width: 20,
                  ),
                  SizedBox(width: 10),
                  Text(
                    "+44 09876543210",
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.black,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
              const HeightGap(gap: 0.010),
              Row(
                children: [
                  Image.asset(
                    AppAssets.call,
                    height: 20,width: 20,
                  ),
                  SizedBox(width: 10),
                  Text(
                    "+44 09876543210",
                    style: TextStyle(
                      fontSize: 14,color: Colors.black,fontWeight: FontWeight.w400),
                  ),
                ],
              ),
              const HeightGap(gap: 0.010),
              Row(
                children: [
                  Image.asset(
                    AppAssets.sms,
                    height: 20,width: 20,
                  ),
                  SizedBox(width: 10),
                  Text(
                    "example123@gmail.com",
                    style: TextStyle(
                      fontSize: 14,color: Colors.black,fontWeight: FontWeight.w400),
                  ),
                ],
              ),
              const HeightGap(gap: 0.30),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _bottomPriceBar(selectedAddressId, totalPrice),
    );
  }
  Widget _bottomPriceBar(String? addressId, double totalPrice) {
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
        child: Row(
          children: [
              Text("₹$totalPrice",
              // "₹${widget.price}",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Consumer<BuyNowProvider>(
                builder: (context, provider, _) {

                  if (provider.isPurchasing) {
                    return Container(
                      height: 40,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.black,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      ),
                    );
                  }

                  return AppButton(
                    height: 40,
                    text: "Proceed to Payment",
                      onTap: () {
                        if (addressId == null) {
                          showSnackBar("Please select address", context);
                          return;
                        }

                        final items = bagBox.values.toList();

                        print("ITEM COUNT: ${items.length}");
                        print("RAW ITEMS: $items");

                        final productIds = items.map((e) => e.productId).toList();

                        print("PRODUCT IDS: $productIds");


                        if (productIds.isEmpty) {
                          showSnackBar("Your bag is empty", context); // ✅ FIX
                          return;
                        }

                        context.read<BuyNowProvider>().purchaseBuyNow(
                          context: context,
                          productIds: productIds,
                          addressId: addressId,
                        );
                      }
                  );
                },
              ),
            )
          ],
        ),
      ),
    );
  }
}


