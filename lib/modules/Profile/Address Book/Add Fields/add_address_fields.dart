import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/common/dimensions.dart';
import '../../../../core/common/toaster.dart';
import '../../../../core/constant/colors.dart';
import '../../../../core/widgets/Filter_BottomSheet.dart';
import '../../../../core/widgets/custom_back_buttons.dart';
import '../../../../core/widgets/custom_buttons.dart';
import '../../../../core/widgets/customtext_fields.dart';
import '../provider/address_provider.dart';

class AddAddressFields extends StatefulWidget {
  final lat;
  final long;
  const AddAddressFields({super.key,required this.lat,required this.long});

  @override
  State<AddAddressFields> createState() => _AddAddressFieldsState();
}

class _AddAddressFieldsState extends State<AddAddressFields> {


  String selectedAddressType = "Home";
  final addressType = ["Home", "Office", "Others"];
  final address1 = TextEditingController();
  final address2 = TextEditingController();
  final locality = TextEditingController();
  final pincode = TextEditingController();


  void _saveAddress(BuildContext context) {
    if (address1.text.trim().isEmpty) {
      showSnackBar("Please enter Address Line 1", context);
      return;
    }

    if (locality.text.trim().isEmpty) {
      showSnackBar("Please enter Locality", context);
      return;
    }

    if (pincode.text.trim().isEmpty || pincode.text.length != 6) {
      showSnackBar("Please enter valid Pincode", context);
      return;
    }

    final body = {
      "addressLine1": address1.text.trim(),
      "addressLine2": address2.text.trim(),
      "locality": locality.text.trim(),
      "pincode": pincode.text.trim(),
      "addressType": selectedAddressType.toLowerCase(),
      "isPrimary": "false",
      "coordinates": jsonEncode([widget.lat, widget.long]),
    };

    Provider.of<AddressProvider>(context, listen: false)
        .addUserAddress(
      context: context,
      body: body,
    );
  }

  @override
  Widget build(BuildContext context) {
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
          "Add Address",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const HeightGap(gap: 0.020),
              sectionTitle("Address Type"),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: addressType.map((cat) {
                  return customChoiceChip(
                    label: cat,
                    isSelected: selectedAddressType == cat,
                    onTap: () => setState(() => selectedAddressType = cat),
                  );
                }).toList(),
              ),
              const HeightGap(gap: 0.020),
              CustomTextField(
                controller: address1,
                  label: "Address Line 1",
                  hintText: "Enter Address Line 1"

              ),
              const HeightGap(gap: 0.020),
              CustomTextField(
                controller: address2,
                  label: "Address Line 2",
                  hintText: "Enter Address Line 2"
              ),
              const HeightGap(gap: 0.020),
              CustomTextField(
                controller: locality,
                  label: "Locality",
                  hintText: "Enter Locality"
              ),
              const HeightGap(gap: 0.020),
              CustomTextField(
                controller: pincode,
                  label: "Pincode",
                  hintText: "Enter Pincode"
              )
            ],
          ),
        ),
      ),
      bottomNavigationBar: _bottomPriceBar(),
    );
  }
  Widget _bottomPriceBar() {
    return SafeArea(
      child: Consumer<AddressProvider>(
        builder: (context, provider, _) {
          return Container(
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
              backgroundColor: Colors.black,
              text: provider.isAddingAddress
                  ? "Saving..."
                  : "Save Address",
              isLoading: provider.isAddingAddress,
              onTap: provider.isAddingAddress
                  ? null
                  : () => _saveAddress(context),
            ),
          );
        },
      ),
    );
  }
  // Widget _bottomPriceBar() {
  //   return SafeArea(
  //     child: Container(
  //       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
  //       decoration: BoxDecoration(
  //         color: appWhite,
  //         boxShadow: [
  //           BoxShadow(
  //             color: Colors.black.withValues(alpha: 0.08),
  //             blurRadius: 8,
  //             offset: const Offset(0, -2),
  //           ),
  //         ],
  //       ),
  //       child: AppButton(
  //         backgroundColor: Colors.black,
  //         text:  "Save Address",
  //         onTap: () { },
  //       ),
  //     ),
  //   );
  // }
}

