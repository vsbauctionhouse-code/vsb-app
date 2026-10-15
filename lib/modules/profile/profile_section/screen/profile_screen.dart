import 'dart:io';

import 'package:Galleria/core/constant/app_fonts.dart';
import 'package:Galleria/core/services/navigation_service.dart';
import 'package:Galleria/core/services/storage_service.dart';
import 'package:Galleria/modules/Authentication/screens/login/login_screen.dart';
import 'package:Galleria/modules/profile/about_us/about_us.dart';
import 'package:Galleria/modules/profile/address_book/address_book_screen/address_book.dart';
import 'package:Galleria/modules/profile/terms_condition/terms_condition.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../../../core/constant/colors.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../core/utils/is_login.dart';
import '../../../../core/utils/provider_ref.dart';
import '../../../../core/widgets/custom_appbar.dart';
import '../../../../core/widgets/custom_text.dart';
import '../../bidding/bidding_screen.dart';
import '../../favourites/favourites_screen.dart';
import '../../help_and_support/help_and_support.dart';
import '../../personal_info/personal_info.dart';
import '../../purchase_history/purchase_history.dart';
import '../../privacy_policy/privacy_policy.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, this.isTab = false});
  final bool isTab;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appWhite,
      appBar: CustomAppBar(
          title: "Profile",
          onBack: () {
            if (widget.isTab) {
              bottomTabsProvider().currentIndex = 0;
            } else {
              NavigationService.pop();
            }
          }),
      body: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 12),
        child: ListView(
          children: [
            const Text(
              "My Account",
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  fontFamily: AppFonts.timesNewRoman),
            ),
            const SizedBox(height: 20),
            ProfileTile(
                title: 'Profile Information',
                icon: Icons.person,
                ontap: () {
                  if (requireLogin()) {
                    return;
                  }
                  NavigationService.push(const PersonalInfo());
                }),
            ProfileTile(
                title: 'Bidding',
                ontap: () {
                  if (requireLogin()) {
                    return;
                  }
                  NavigationService.push(const BiddingScreen());
                },
                icon: Icons.gavel),
            ProfileTile(
                title: 'Purchase History',
                ontap: () {
                  if (requireLogin()) {
                    return;
                  }
                  NavigationService.push(const PurchaseHistory());
                },
                icon: Icons.history),
            ProfileTile(
                title: 'Address Book',
                ontap: () {
                  if (requireLogin()) {
                    return;
                  }
                  NavigationService.push(const AddressBook());
                },
                icon: Icons.location_on_outlined),
            // ProfileTile(
            //     title: 'Favourites',
            //     ontap: () {
            //       if (requireLogin()) {
            //         return;
            //       }
            //       NavigationService.push(const Favourites());
            //     },
            //     icon: Icons.favorite_border),
            const SizedBox(height: 10),


            const Text(
              "Policies",
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  fontFamily: AppFonts.timesNewRoman),
            ),
            const SizedBox(height: 6),
            ProfileTile(
                title: 'Help & Support',
                ontap: () {
                  NavigationService.push(const HelpAndSupport());
                },
                icon: Icons.support_agent),
            ProfileTile(
                title: 'About Us',
                ontap: () {
                  NavigationService.push(const AboutUs());
                },
                icon: Icons.info_outline),
            ProfileTile(
                title: 'Terms & Conditions',
                ontap: () {
                  NavigationService.push(const TermsCondition());
                },
                icon: Icons.description_outlined),
            ProfileTile(
                title: 'Privacy Policy',
                ontap: () {
                  NavigationService.push(const PrivacyPolicy());
                },
                icon: Icons.privacy_tip_outlined),

            ProfileTile(
              title: 'Logout',
              icon: Icons.logout,
              ontap: () {
                showLogoutDialog(context);
              },
            ),

            if (Platform.isIOS && !AuthService.instance.isGuestUser)
              ProfileTile(
                title: 'Delete Account',
                icon: Icons.delete,
                ontap: () {
                  showCupertinoDialog(
                    context: context,
                    builder: (BuildContext context) {
                      return CupertinoAlertDialog(
                        title: CustomText(text: 'Delete Account Request'),
                        content: const Padding(
                          padding: EdgeInsets.only(top: 12.0),
                          child: CustomText(
                            text:
                            'We have received a deletion request for your account.\n\n'
                                'Please give us at least 3 months to delete your account completely.',
                          ),
                        ),
                        actions: [
                          CupertinoDialogAction(
                            isDefaultAction: true,
                            child: const CustomText(text: 'OK'),
                            onPressed: () {
                              Navigator.of(context).pop();
                            },
                          ),
                        ],
                      );
                    },
                  );
                  // showLogoutDialog(context);
                },
              ),
          ],
        ),
      ),
    );
  }

  void showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.logout_rounded,
                  size: 40,
                  color: Colors.black,
                ),
                const SizedBox(height: 16),
                const Text(
                  "Logout",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  "Are you sure you want to logout from your account?",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        child: const Text(
                          "No",
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.black54,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 12),

                    /// YES BUTTON
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: () {
                          bottomTabsProvider().currentIndex = 0;
                          StorageService.instance.clear();
                          NavigationService.pushAndRemoveUntil(LoginScreen());
                        },
                        child: const Text(
                          "Yes, Logout",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                )
              ],
            ),
          ),
        );
      },
    );
  }
}

class ProfileTile extends StatelessWidget {
  const ProfileTile(
      {super.key,
      required this.title,
      required this.ontap,
      required this.icon});
  final String title;
  final IconData icon;
  final void Function() ontap;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(bottom: 5),
      margin: const EdgeInsets.only(bottom: 5),
      decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: Colors.grey.shade300))),
      child: ListTile(
        onTap: ontap,
        leading: Container(
          height: 30,
          width: 30,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: primaryColor,
          ),
          child: Icon(
            icon,
            color: themeBlack2,
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(
              fontSize: 14,
              fontFamily: AppFonts.helvetica,
              fontWeight: FontWeight.w400),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          color: themeBlack,
          size: 20,
        ),
      ),
    );
  }
}
