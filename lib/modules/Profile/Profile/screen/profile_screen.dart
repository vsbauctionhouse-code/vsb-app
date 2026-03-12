import 'package:Galleria/modules/Profile/About%20Us/about_us.dart';
import 'package:Galleria/modules/Profile/Address%20Book/Address_Book/address_book.dart';
import 'package:Galleria/modules/Profile/Terms%20&%20Condtition/terms_condition.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/common/navigation.dart';
import '../../../../core/constant/colors.dart';
import '../../../../core/widgets/custom_back_buttons.dart';
import '../../../Authentication/provider/auth_provider.dart';
import '../../Bidding/bidding_screen.dart';
import '../../Favourites/favourites.dart';
import '../../Help and support/help_and_support.dart';
import '../../Personal Info/personal_info.dart';
import '../../Purchase History/purchase_history.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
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
          "Profile",
          style: TextStyle(fontSize: 18,fontWeight: FontWeight.w400,color: Colors.black),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 12),
        child:  ListView(
          children: [
            const Text(
              "Personal Information",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 20),
            ProfileTile(title: 'Profile Information', icon: Icons.person,ontap: () {
              changeScreen(context, const PersonalInfo());
            }),
            ProfileTile(title: 'Bidding', ontap: () {
              changeScreen(context, const BiddingScreen());
            },icon: Icons.person),
            ProfileTile(title: 'Purchase History', ontap: () {
              changeScreen(context, PurchaseHistory());
            },icon: Icons.person),
            ProfileTile(title: 'Address Book', ontap: () {
              changeScreen(context, AddressBook());
            },icon: Icons.person),
            ProfileTile(title: 'Favourites', ontap: () {
              changeScreen(context, Favourites());
            },icon: Icons.favorite),

            const SizedBox(height: 10),
            const Text("Policies",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),

            ProfileTile(title: 'Help & Support', ontap: () {
              changeScreen(context, HelpAndSupport());},icon: Icons.help),
            ProfileTile(title: 'About Us', ontap: () {
              changeScreen(context, AboutUs());},icon: Icons.person),
            ProfileTile(title: 'Terms & Conditions', ontap: () {
              changeScreen(context, TermsCondition());
            },icon: Icons.person),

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
            color:  Colors.black,
          ),
          child: Icon(
            icon,
            color: Colors.white,
          ),
        ),

        title: Text(
          title,
          style: const TextStyle(fontSize: 15),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios,color: themeBlack,size: 20,
        ),
      ),
    );
  }
}