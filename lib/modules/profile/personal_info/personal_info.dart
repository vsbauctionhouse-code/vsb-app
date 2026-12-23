import 'dart:io';

import 'package:Galleria/core/constant/app_assets.dart';
import 'package:Galleria/core/widgets/custom_statusbar_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../../core/common/common_text.dart';
import '../../../core/constant/app_fonts.dart';
import '../../../core/constant/colors.dart';
import '../../../core/widgets/custom_back_buttons.dart';
import '../../../core/widgets/custom_buttons.dart';
import '../../../core/widgets/custom_cached_image.dart';
import '../../../core/widgets/shimmer_effects.dart';
import '../profile_section/model/profile_model.dart';
import '../profile_section/provider/profile_provider.dart';

class PersonalInfo extends StatefulWidget {
  const PersonalInfo({super.key});

  @override
  State<PersonalInfo> createState() => _PersonalInfoState();
}

class _PersonalInfoState extends State<PersonalInfo> {
  final TextEditingController dobController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController mobileController = TextEditingController();

  final FocusNode _nameFocus = FocusNode();
  final FocusNode _mobileFocus = FocusNode();

  bool _initialized = false;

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

  String formatDob(String? isoDate) {
    if (isoDate == null || isoDate.isEmpty) return '';

    final DateTime parsedDate = DateTime.parse(isoDate).toLocal();

    return "${parsedDate.day.toString().padLeft(2, '0')}-"
        "${parsedDate.month.toString().padLeft(2, '0')}-"
        "${parsedDate.year}";
  }
  

  void _setInitialData(UserProfileModel profile) {
    if (_initialized) return;

    nameController.text = profile.fullName;
    mobileController.text = profile.mobile;
    emailController.text = profile.email;
    dobController.text = formatDob(profile.dob);
    _initialized = true;
  }

  @override
  void dispose() {
    _nameFocus.dispose();
    _mobileFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomStatusbarScreen(
      child: ChangeNotifierProvider(
        create: (_) => ProfileProvider()..fetchProfile(),
        child: Scaffold(
            backgroundColor: cardBgColor,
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
            body: Consumer<ProfileProvider>(builder: (context, provider, _) {
              if (provider.isLoading) {
                return buildProfileShimmer();
              }
              final profile = provider.profile;
              if (profile != null) {
                _setInitialData(profile);
              }
      
              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 22, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const CommonText(
                      text: "Personal Information",
                      fontSize: 28,
                      fontFamily: AppFonts.timesNewRoman,
                      color: themeBlack2,
                    ),
                    const SizedBox(height: 22),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      decoration: BoxDecoration(
                        color: appWhite,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        children: [
                          _photoRow(profile),
                          _divider(),
                          _infoRow(
                            label: "Full Name",
                            isRequired: true,
                            controller: nameController,
                            focusNode: _nameFocus,
                            linkText: "Edit name",
                            onLinkTap: _nameFocus.requestFocus,
                          ),
                          _divider(),
                          _infoRow(
                            label: "Email",
                            controller: emailController,
                            readOnly: true,
                          ),
                          _divider(),
                          _infoRow(
                            label: "Mobile Number",
                            isRequired: true,
                            controller: mobileController,
                            focusNode: _mobileFocus,
                            keyboardType: TextInputType.phone,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(10),
                            ],
                            linkText: "Edit mobile number",
                            onLinkTap: _mobileFocus.requestFocus,
                          ),
                          _divider(),
                          _infoRow(
                            label: "Date of Birth",
                            isRequired: true,
                            controller: dobController,
                            readOnly: true,
                            onTap: _pickDob,
                            linkText: "Change date of birth",
                            onLinkTap: _pickDob,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            })),
      ),
    );
  }

  Future<void> _pickDob() async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (pickedDate != null) {
      dobController.text =
          "${pickedDate.day.toString().padLeft(2, '0')}-"
          "${pickedDate.month.toString().padLeft(2, '0')}-"
          "${pickedDate.year}";
    }
  }

  Widget _photoRow(UserProfileModel? profile) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _label("Profile Photo"),
                _link("Change photo", _pickImage),
              ],
            ),
          ),
          GestureDetector(
            onTap: _pickImage,
            child: ClipOval(
              child: _profileImage != null
                  ? Image.file(
                      _profileImage!,
                      height: 72,
                      width: 72,
                      fit: BoxFit.cover,
                    )
                  : (profile?.profilePhoto != null &&
                          profile!.profilePhoto!.isNotEmpty)
                      ? CustomCachedImage(
                          imageUrl: profile.profilePhoto!,
                          height: 72,
                          width: 72,
                          fit: BoxFit.cover,
                        )
                      : Image.asset(
                          AppAssets.phoneUser,
                          height: 72,
                          width: 72,
                          fit: BoxFit.cover,
                        ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow({
    required String label,
    required TextEditingController controller,
    bool isRequired = false,
    bool readOnly = false,
    FocusNode? focusNode,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
    VoidCallback? onTap,
    String? linkText,
    VoidCallback? onLinkTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _label(label, isRequired: isRequired),
          const SizedBox(height: 4),
          TextField(
            controller: controller,
            focusNode: focusNode,
            readOnly: readOnly,
            onTap: onTap,
            keyboardType: readOnly ? TextInputType.none : keyboardType,
            inputFormatters: inputFormatters,
            cursorColor: themeBlack,
            style: TextStyle(
              fontSize: 15,
              color: themeBlack.withValues(alpha: 0.75),
              fontFamily: AppFonts.helvetica,
            ),
            decoration: const InputDecoration(
              isDense: true,
              contentPadding: EdgeInsets.symmetric(vertical: 4),
              border: InputBorder.none,
              hintText: "Not added",
              hintStyle: TextStyle(
                fontSize: 15,
                color: themeRed,
                fontFamily: AppFonts.helvetica,
              ),
            ),
          ),
          if (linkText != null && onLinkTap != null) _link(linkText, onLinkTap),
        ],
      ),
    );
  }

  Widget _label(String text, {bool isRequired = false}) {
    return Row(
      children: [
        Flexible(
          child: CommonText(
            text: text,
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: themeBlack2,
          ),
        ),
        if (isRequired)
          const CommonText(text: " *", fontSize: 15, color: themeRed),
      ],
    );
  }

  Widget _link(String text, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: CommonText(
          text: text,
          color: themeBlack2,
          decoration: TextDecoration.underline,
        ),
      ),
    );
  }

  Widget _divider() =>
      Divider(height: 1, thickness: 1, color: themeBlack.withValues(alpha: 0.1));

  Widget _bottomBar() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12,vertical: 10),
        child: AppButton(
          backgroundColor: primaryColor,
          textColor: themeBlack,
          text: "Save",
          onTap: () {
            final provider = context.read<ProfileProvider>();

            provider.updateProfile(
              context: context,
              fullName: nameController.text.trim(),
              mobile: mobileController.text.trim().isEmpty
                  ? null
                  : mobileController.text.trim(),
              dob: dobController.text.trim().isEmpty
                  ? null
                  : dobController.text.trim(),
              profilePhoto: _profileImage
            );
          },
        ),
      ),
    );
  }
}
