import 'dart:math';

import 'package:flutter/material.dart';

import '../../../../core/common/dimensions.dart';
import '../../../../core/common/navigation.dart';
import '../../../../core/constant/colors.dart';
import '../../../../core/widgets/Filter_BottomSheet.dart';
import '../../../../core/widgets/custom_back_buttons.dart';
import '../../../../core/widgets/custom_buttons.dart';
import '../../../../core/widgets/customtext_fields.dart';
import '../Add Address/add_address.dart';

class AddAddressFields extends StatefulWidget {
  const AddAddressFields({super.key});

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
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: appWhite,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 8,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: AppButton(
          text:  "Save Address",
          onTap: () { },
        ),
      ),
    );
  }
}

