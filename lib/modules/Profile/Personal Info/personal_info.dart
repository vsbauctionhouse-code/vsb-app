import 'dart:io';

import 'package:Galleria/core/constant/app_assets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/common/dimensions.dart';
import '../../../core/constant/colors.dart';
import '../../../core/widgets/custom_back_buttons.dart';
import '../../../core/widgets/custom_buttons.dart';
import '../../../core/widgets/customtext_fields.dart';

class PersonalInfo extends StatefulWidget {
  const PersonalInfo({super.key});

  @override
  State<PersonalInfo> createState() => _PersonalInfoState();
}

class _PersonalInfoState extends State<PersonalInfo> {

  final TextEditingController dobController = TextEditingController();

  File? _profileImage;
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage() async {
    final XFile? pickedFile =
    await _picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _profileImage = File(pickedFile.path);
      });
    }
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
          "Personal Information",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
        centerTitle: true,
      ),
      bottomNavigationBar: _bottomBar(),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 12),
          child: Column(
            children: [
              const HeightGap(gap: 0.012),
              Center(
                child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(75),
                      child: _profileImage != null
                          ? Image.file(
                        _profileImage!,
                        height: 120,
                        width: 120,
                        fit: BoxFit.cover,
                      )
                          : Image.asset(
                        AppAssets.phoneUser,
                        height: 120,
                        width: 120,
                        fit: BoxFit.cover,
                      ),
                    ),

                    Positioned(
                      right: 4,
                      bottom: 4,
                      child: GestureDetector(
                        onTap: _pickImage,
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(
                            color: Colors.black,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.camera_alt_outlined,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const HeightGap(gap: 0.012),

              CustomTextField(
                label: "Full Name",
                hintText: "Enter Full name",
                isRequired: true,
              ),
              const HeightGap(gap: 0.015),
              CustomTextField(
                label: "Email",
                hintText: "Enter Email",
                keyboardType: TextInputType.none,
                readOnly: true,        // 👈 non-tappable
                enabled: false,
                isRequired: false,
              ),
              const HeightGap(gap: 0.015),
              CustomTextField(
                label: "Mobile Number",
                hintText: "Enter Mobile Number",
                keyboardType: TextInputType.phone,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10),
                ],
                isRequired: true,
              ),
              const HeightGap(gap: 0.015),
              CustomTextField(
                label: "D.O.B",
                hintText: "Select D.O.B",
                keyboardType: TextInputType.none,
                isRequired: true,
                readOnly: true, // 👈 prevent keyboard
                onTap: () async {
                  DateTime? pickedDate = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime(1900),
                    lastDate: DateTime.now(), // 👈 NOT more than current date
                  );

                  if (pickedDate != null) {
                    dobController.text =
                    "${pickedDate.day.toString().padLeft(2, '0')}-"
                        "${pickedDate.month.toString().padLeft(2, '0')}-"
                        "${pickedDate.year}";
                  }
                },
                controller: dobController,
              ),

              const HeightGap(gap: 0.020),
            ],
          ),
        ),
      ),
    );
  }
  Widget _bottomBar() {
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
          text:  "Save",
          onTap: () {
            // changeScreen(context, AddAddress());
          },
        ),
      ),
    );
  }
}
