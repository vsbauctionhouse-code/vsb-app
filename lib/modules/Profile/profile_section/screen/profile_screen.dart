import 'package:Galleria/core/constant/app_fonts.dart';
import 'package:Galleria/core/services/navigation_service.dart';
import 'package:Galleria/modules/profile/about_us/about_us.dart';
import 'package:Galleria/modules/profile/address_book/address_book_screen/address_book.dart';
import 'package:Galleria/modules/profile/terms_condition/terms_condition.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/common/navigation.dart';
import '../../../../core/constant/colors.dart';
import '../../../../core/utils/provider_ref.dart';
import '../../../../core/widgets/custom_appbar.dart';
import '../../../authentication/provider/auth_provider.dart';
import '../../bidding/bidding_screen.dart';
import '../../favourites/favourites_screen.dart';
import '../../help_and_support/help_and_support.dart';
import '../../personal_info/personal_info.dart';
import '../../purchase_history/purchase_history.dart';
import '../../privacy_policy/privacy_policy.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key,this.isTab=false});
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
        onBack: (){
          if(widget.isTab){
            bottomTabsProvider().currentIndex = 0;
          }else{
            NavigationService.pop();
          }
        }
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 12),
        child:  ListView(
          children: [
            const Text(
              "Personal Information",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600,fontFamily: AppFonts.timesNewRoman),
            ),
            const SizedBox(height: 20),
            ProfileTile(title: 'Profile Information', icon: Icons.person,ontap: () {
              changeScreen(context, const PersonalInfo());}),
            ProfileTile(title: 'Bidding', ontap: () {
              changeScreen(context, const BiddingScreen());},icon:Icons.gavel),
            ProfileTile(title: 'Purchase History', ontap: () {
              changeScreen(context, PurchaseHistory());},icon: Icons.history),
            ProfileTile(title: 'Address Book', ontap: () {
              changeScreen(context, AddressBook());},icon: Icons.location_on_outlined),
            ProfileTile(title: 'Favourites', ontap: () {
              changeScreen(context, Favourites());},icon: Icons.favorite_border),

            const SizedBox(height: 10),
            const Text("Policies",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600,fontFamily: AppFonts.timesNewRoman),
            ),
            const SizedBox(height: 6),

            ProfileTile(title: 'Help & Support', ontap: () {
              changeScreen(context, HelpAndSupport());},icon: Icons.support_agent),
            ProfileTile(title: 'About Us', ontap: () {
              changeScreen(context, AboutUs());},icon: Icons.info_outline),
            ProfileTile(title: 'Terms & Conditions', ontap: () {
              changeScreen(context, TermsCondition());},icon: Icons.description_outlined),

            ProfileTile(title: 'Privacy Policy', ontap: () {
              changeScreen(context, PrivacyPolicy());},icon: Icons.privacy_tip_outlined),
            ProfileTile(
              title: 'Logout',
              icon: Icons.logout,
              ontap: () {
                showLogoutDialog(context);
              },
            ),
            // ProfileTile(title: 'Logout', ontap: () {
            //   context.read<AuthProvider>().logout(context);
            // },icon: Icons.logout),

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

                    /// NO BUTTON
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
                          Navigator.pop(context);

                          context.read<AuthProvider>().logout(context);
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
  const ProfileTile({super.key, required this.title, required this.ontap,required this.icon});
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
            color:  primaryColor,
          ),
          child: Icon(
            icon,
            color: themeBlack2,
          ),
        ),

        title: Text(
          title,
          style: const TextStyle(fontSize: 14,fontFamily: AppFonts.helvetica,fontWeight: FontWeight.w400),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios,color: themeBlack,size: 20,
        ),
      ),
    );
  }
}