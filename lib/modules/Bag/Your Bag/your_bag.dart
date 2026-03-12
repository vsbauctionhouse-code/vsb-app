import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/common/dimensions.dart';
import '../../../core/common/toaster.dart';
import '../../../core/constant/app_assets.dart';
import '../../../core/constant/colors.dart';
import '../../../core/widgets/carousal_custom_cards widget.dart';
import '../../../core/widgets/custom_back_buttons.dart';
import '../../../core/widgets/custom_buttons.dart';
import '../../../core/widgets/custom_rows.dart';
import '../../Buy Now/provider/buyNow_provider.dart';
import '../../Profile/Address Book/provider/address_provider.dart';

class YourBag extends StatefulWidget {
  String productId;
  final String price;
  final String productName;
  final String photo;

  YourBag({super.key,required this.price,required this.photo,required this.productName,
  required this.productId});

  @override
  State<YourBag> createState() => _YourBagState();
}

class _YourBagState extends State<YourBag> {

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AddressProvider>().fetchUserAddresses();
    });
  }

  @override
  Widget build(BuildContext context) {

    final addressProvider = context.watch<AddressProvider>();
    final selectedAddressId = addressProvider.selectedAddress?.id;

    return Scaffold(
      backgroundColor: appWhite,
      appBar: AppBar(
        backgroundColor: appWhite,
        elevation: 0,
        scrolledUnderElevation: 0,
        leadingWidth: 44,
        leading: Padding(
          padding: const EdgeInsets.only(left: 8),
          child: CustomBackButtons(),
        ),

        title: const Text(
          "Your Bag",
          style: TextStyle(fontSize: 18,fontWeight: FontWeight.w400,color: Colors.black),
        ),
        centerTitle: true,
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
              ImageRowSection(
                title:widget.productName,
                image:widget.photo,
              ),
              const HeightGap(gap: 0.020),
              BillingContainer(
                product: widget.productName,
                price: "₹${widget.price}",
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
      bottomNavigationBar: _bottomPriceBar(selectedAddressId),
    );
  }
  Widget _bottomPriceBar(String? addressId) {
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
            Text(
              "₹${widget.price}",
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

                      if(addressId == null){
                        showSnackBar("Please select address", context);
                        return;
                      }

                      context.read<BuyNowProvider>().purchaseBuyNow(
                        context: context,
                        productId: widget.productId,
                        addressId: addressId,
                      );

                    },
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


