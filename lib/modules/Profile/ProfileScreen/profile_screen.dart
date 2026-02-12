import 'package:flutter/material.dart';

import '../../../core/common/navigation.dart';
import '../../../core/constant/colors.dart';
import '../../../core/widgets/custom_back_buttons.dart';
import '../Personal Info/personal_info.dart';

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
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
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

            ProfileTile(title: 'Personal Information', icon: Icons.person,ontap: () {
              changeScreen(context, const PersonalInfo());
            }),
            ProfileTile(title: 'Bidding', ontap: () {},icon: Icons.person),
            ProfileTile(title: 'Purchase History', ontap: () {},icon: Icons.person),
            ProfileTile(title: 'Address Book', ontap: () {},icon: Icons.person),

            const SizedBox(height: 10),
            const Text(
              "Policies",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 10),

            ProfileTile(title: 'Help & Support', ontap: () {},icon: Icons.help),
            ProfileTile(title: 'About Us', ontap: () {},icon: Icons.person),
            ProfileTile(title: 'Terms & Conditions', ontap: () {},icon: Icons.person),

          ],
        ),
      ),
    );
  }
}

class ProfileTile extends StatelessWidget {
  const ProfileTile({super.key, required this.title, required this.ontap,required this.icon});
  final String title;
  final icon;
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
          style: const TextStyle(fontFamily: 'semibold', fontSize: 15),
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