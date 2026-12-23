import 'dart:io';
import 'package:Galleria/core/constant/app_assets.dart';
import 'package:Galleria/core/constant/app_fonts.dart';
import 'package:Galleria/core/network/api_helper.dart';
import 'package:Galleria/core/services/navigation_service.dart';
import 'package:Galleria/core/utils/provider_ref.dart';
import 'package:Galleria/core/utils/run_after_build.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../../core/common/toaster.dart';
import '../../../core/constant/colors.dart';
import '../../../core/widgets/custom_appbar.dart';
import '../../../core/widgets/custom_buttons.dart';
import '../../../core/widgets/custom_rows.dart';
import '../../../core/widgets/customtext_fields.dart';
import '../../../core/widgets/shimmer_effects.dart';
import '../dialog/sell_type_dialog.dart';
import '../model/category_model.dart';
import '../provider/sell_with_us_provider.dart';

class SubmissionForm extends StatefulWidget {
  const SubmissionForm({super.key, required this.sellType});

  final SellType sellType;

  @override
  State<SubmissionForm> createState() => _SubmissionFormState();
}

class _SubmissionFormState extends State<SubmissionForm> {

  @override
  void initState() {
    super.initState();
    runAfterBuild(()async{
      await sellWithUsProvider().fetchSellCategories();
    });
  }

  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController antiqueListingController = TextEditingController();
  final TextEditingController acquiredFromController = TextEditingController();

  String? selectedCategory;
  String? selectedCategoryId;

  String? selectCountry;

  final ImagePicker _picker = ImagePicker();

  final List<XFile> _images = [];

  Future<void> _pickImage() async {
    if (_images.length >= 4) return;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text("Gallery"),
                onTap: () {
                  NavigationService.pop();
                  _pickFromSource(ImageSource.gallery);
                },
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text("Camera"),
                onTap: () {
                  NavigationService.pop();
                  _pickFromSource(ImageSource.camera);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  static const List<String> countryList = [
    "India","United States",
    "Canada","United Kingdom","Australia","Germany","France","Italy","Spain",
    "Brazil","Mexico","China","Japan","South Korea","Singapore",
    "UAE","Saudi Arabia","South Africa","New Zealand","Netherlands",
  ];

  bool _validateStep1(BuildContext context) {
    if (selectedCategory == null || selectedCategory!.isEmpty) {
      showSnackBar("Please select a category", context);
      return false;
    }

    if (descriptionController.text.trim().isEmpty) {
      showSnackBar("Please enter description", context);
      return false;
    }

    return true;
  }

  bool _validateStep2(BuildContext context) {
    if (_images.length < 2) {
      showSnackBar("Please upload at least 2 images", context);
      return false;
    }

    if (selectCountry == null || selectCountry!.isEmpty) {
      showSnackBar("Please select country", context);
      return false;
    }

    if (antiqueListingController.text.trim().isEmpty) {
      showSnackBar("Please enter listing period", context);
      return false;
    }

    return true;
  }

  @override
  Widget build(BuildContext context) {
    developerPrint('sellTypess    ${widget.sellType}');
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: appWhite,
      appBar: const CustomAppBar(
        title: "Sell with Galleria VSB",
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _stepper(),
              const SizedBox(height: 24),
              _stepContent(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _bottomPriceBar(),
    );
  }
  Widget _bottomPriceBar() {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return AnimatedPadding(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SafeArea(
        child: Consumer<SellWithUsProvider>(
          builder: (context, provider, _) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12,vertical: 10),
              child: AppButton(
                height: 40,
                backgroundColor: primaryColor,
                textColor: themeBlack,
                text: currentStep == 3 ? "Submit" : "Continue",
                isLoading: provider.isSubmitting,
                onTap: () async {

                  // if (currentStep < 3) {
                  //   setState(() {
                  //     currentStep++;
                  //   });
                  // }
                  if (currentStep == 1) {
                    if (_validateStep1(context)) {
                      setState(() {
                        currentStep++;
                      });
                    }
                  }
                  else if (currentStep == 2) {
                    if (_validateStep2(context)) {
                      setState(() {
                        currentStep++;
                      });
                    }
                  }
                  else {
                    List<File> imageFiles = _images.map((e) => File(e.path)).toList();

                    await Provider.of<SellWithUsProvider>(context, listen: false)
                        .addUserProduct(
                      context: context,
                      categoryId: selectedCategoryId ?? "",
                      country: selectCountry ?? "",
                      acquiredFrom: acquiredFromController.text.trim(),
                      listingPeriod: antiqueListingController.text,
                      description: descriptionController.text,
                      photos: imageFiles,
                      endPoint: widget.sellType== SellType.sellWithUs ? 'add-user-product' : 'private-selling',
                    );
                  }
                },
              ),
            );
          },
        ),
      ),
    );
  }

  int currentStep = 1;
  Widget _stepper() {
    return Row(
      children: [
        _stepCircle(step: 1, isActive: currentStep >= 1),
        _stepLine(isActive: currentStep >= 2),
        _stepCircle(step: 2, isActive: currentStep >= 2),
        _stepLine(isActive: currentStep >= 3),
        _stepCircle(step: 3, isActive: currentStep >= 3),
      ],
    );
  }

  Widget _stepContent() {
    if (currentStep == 1) {
      return Consumer<SellWithUsProvider>(
          builder: (context, provider, child) {
            if (provider.isLoading) {
              return buildSellStepOneShimmer();
            }

            List<CategoryModel> categories = provider.categoryList;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                CustomTextField(
                  label: "Category",
                  hintText: "Select category",
                  isDropdown: true,
                  useSimpleDropdown: true,
                  dropdownItems: categories.map((e) => e.categoryName).toSet().toList(),
                  selectedValue: selectedCategory,
                  onChanged: (value) {
                    setState(() {
                      selectedCategory = value;

                      selectedCategoryId = categories
                          .firstWhere((e) => e.categoryName == value)
                          .id;
                    });
                  },
                ),
                SizedBox(height: 12),
                CustomTextField(
                  label: "Description",
                  controller: descriptionController,
                  hintText: "Describe your item",
                  isDescription: true,
                  maxLines: 4,
                ),
              ],
            );
          });
    } else if (currentStep == 2) {
      return  Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Upload Photos",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700,fontFamily: AppFonts.helvetica),
          ),
          SizedBox(height: 6),
          Text(
            "Photos (3) & DocumentsMinimum 3 photos. Include front, back and details",
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w400,fontFamily: AppFonts.helvetica),
          ),
          SizedBox(height: 20),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _images.length < 4 ? _images.length + 1 : 4,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              mainAxisExtent: 160,
            ),
            itemBuilder: (context, index) {
              if (index < _images.length) {
                return _imagePreviewBox(_images[index]);
              }
              return _uploadImageBox(onTap: _pickImage);
            },
          ),

          SizedBox(height: 10,),
          Text(
            "More Details about item",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700,fontFamily: AppFonts.helvetica),
          ),
          SizedBox(height: 10),
          CustomTextField(
            label: "Where is the item located?",
            hintText: "Select Country",
            isDropdown: true,
            dropdownItems: countryList,
            selectedValue: selectCountry,
            onChanged: (value) {
              setState(() {
                selectCountry = value;
              });
            },
          ),
          SizedBox(height: 10),
          CustomTextField(
            controller: acquiredFromController,
            label: "Where did you acquire it? (Optional)",
            hintText: "eg, London, Washington DC",
            isRequired: false,
          ),
          SizedBox(height: 10),
          CustomTextField(
            controller: antiqueListingController,
            label: "Antique Listing Period",
            hintText: "e.g. 1 month, 2 months",
            isRequired: true,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(2)
            ],
          )

        ],
      );
    } else {
      return  Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Category",
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700,fontFamily: AppFonts.helvetica),
          ),
          SizedBox(height: 8),
          InlineEditText(
            initialText: selectedCategory ?? "No category selected",
            onChanged: (value) {
              setState(() {
                selectedCategory = value;
              });
            },
          ),
          SizedBox(height: 10),
          Text(
            "Item Details",
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600,fontFamily: AppFonts.helvetica),
          ),
          SizedBox(height: 6),
          InlineEditText(
            initialText: descriptionController.text.isNotEmpty
                ? descriptionController.text
                : "No description added",
            onChanged: (value) {
              descriptionController.text = value;
            },
          ),
          SizedBox(height: 8),
          Text("Photos",
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600,fontFamily: AppFonts.helvetica),
          ),
          SizedBox(height: 4),
          Text("Photos Include front, back and details",
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w400),),
          SizedBox(height: 4),
          _reviewImageGrid(),
          SizedBox(height: 10),
          Text("Where is the item located?",
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600,fontFamily: AppFonts.helvetica),
          ),
          SizedBox(height: 4),
          InlineEditText(
            initialText: selectCountry ?? "Not selected",
            onChanged: (value) {
              setState(() {
                selectCountry = value;
              });
              },
          ),
          SizedBox(height: 10),
          Text("Listing Period",
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600,fontFamily: AppFonts.helvetica),
          ),
          SizedBox(height: 4),
          InlineEditText(
            initialText: antiqueListingController.text.isNotEmpty
                ? antiqueListingController.text
                : "Not provided",
            onChanged: (value) {
              antiqueListingController.text = value;
            },
          ),
          // Text(
          //   "Where did you acquire it? (Optional)",
          //   style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          // ),
          // SizedBox(height: 4),
          // InlineEditText(
          //   initialText: "Acquire text here",
          //   onChanged: (value) {
          //     debugPrint("Updated text: $value");
          //   },
          // ),
          SizedBox(height: 10),
        ],
      );
    }
  }

  Widget _stepCircle({required int step, required bool isActive}) {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isActive ? primaryColor : Colors.grey.shade300,
      ),
      child: Center(
        child: Text(
          step.toString(),
          style: TextStyle(
            color: themeBlack,
            fontWeight: FontWeight.w600,
            fontFamily: AppFonts.helvetica
          ),
        ),
      ),
    );
  }

  Widget _stepLine({required bool isActive}) {
    return Expanded(
      child: Container(
        height: 2,
        color: isActive ? primaryColor : Colors.grey.shade300,
      ),
    );
  }

  Widget _uploadImageBox({required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFF3F4F6),
              Color(0xFFE5E7EB),
            ],
          ),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
             Image.asset(AppAssets.gallery,
              height: 35,width: 35,
            ),
            const SizedBox(height: 8),
            const Text("Tap to add photos",
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 13,fontWeight: FontWeight.w500,color: Colors.black87),
            ),
          ],
        ),
      ),
    );
  }

  Widget _imagePreviewBox(XFile image) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.file(
            File(image.path),
            width: double.infinity,
            height: double.infinity,
            fit: BoxFit.cover,
          ),
        ),
        Positioned(
          top: 6,
          right: 6,
          child: GestureDetector(
            onTap: () {
              setState(() {
                _images.remove(image);
              });
            },
            child: Container(
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(20),
              ),
              padding: const EdgeInsets.all(4),
              child: const Icon(
                  Icons.close,
                  color: Colors.white,size: 16),
            ),
          ),
        ),
      ],
    );
  }

  // Widget _assetImageGrid() {
  //   return GridView.builder(
  //     shrinkWrap: true,
  //     physics: const NeverScrollableScrollPhysics(),
  //     itemCount: assetImages.length,
  //     gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
  //       crossAxisCount: 2,
  //       crossAxisSpacing: 12,
  //       mainAxisSpacing: 12,
  //       childAspectRatio: 1,
  //     ),
  //     itemBuilder: (context, index) {
  //       return GestureDetector(
  //         onTap: () {
  //           debugPrint("Tapped image $index");
  //         },
  //         child: Container(
  //           decoration: BoxDecoration(
  //             borderRadius: BorderRadius.circular(12),
  //             border: Border.all(color: Colors.grey.shade300),
  //           ),
  //           child: ClipRRect(
  //             borderRadius: BorderRadius.circular(12),
  //             child: Image.asset(
  //               assetImages[index],
  //               fit: BoxFit.cover,
  //               width: double.infinity,
  //               height: double.infinity,
  //             ),
  //           ),
  //         ),
  //       );
  //     },
  //   );
  // }

  Widget _reviewImageGrid() {
    if (_images.isEmpty) {
      return const Text("No photos uploaded");
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _images.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        mainAxisExtent: 140,
      ),
      itemBuilder: (context, index) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.file(
            File(_images[index].path),
            fit: BoxFit.cover,
          ),
        );
      },
    );
  }

  Future<void> _pickFromSource(ImageSource source) async {
    final XFile? image = await _picker.pickImage(
      source: source,
      imageQuality: 80,
    );

    if (image != null) {
      setState(() {
        _images.add(image);
      });
    }
  }
}


