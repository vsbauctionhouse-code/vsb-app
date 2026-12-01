import 'package:Galleria/core/services/navigation_service.dart';
import 'package:flutter/material.dart';
import 'package:Galleria/core/constant/app_assets.dart';
import 'package:Galleria/core/constant/colors.dart';
import 'package:Galleria/core/widgets/custom_text.dart';
import 'package:Galleria/modules/bag/your_bag/your_bag.dart';
import 'package:Galleria/modules/profile/profile_section/provider/profile_provider.dart';
import 'package:Galleria/modules/profile/profile_section/screen/profile_screen.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import '../../../authentication/hive_local_storage/cart_item.dart';
import '../../notification_screen/page/notification_screen.dart';

class HomeAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  final bool isGuestUser;
  final VoidCallback onRequireLogin;

   HomeAppBar({
    super.key,
    required this.isGuestUser,
    required this.onRequireLogin,
  });

  final Box<CartItem> cartBox = Hive.box<CartItem>('cartBox');

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  bool _checkLogin() {
    if (!isGuestUser) {
      return false;
    }

    onRequireLogin();
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: appWhite,
      surfaceTintColor: appWhite,
      elevation: 2,
      automaticallyImplyLeading: false,
      titleSpacing: 0,
      title: _buildProfile(),

      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: Row(
            children: [
              _buildCartButton(),
              const SizedBox(width: 10),
              _buildNotificationButton(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildProfile() {
    return Padding(
      padding: const EdgeInsets.only(left: 12, right: 8),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Image.asset(
          AppAssets.vsbLogoIcon,
          height: 32,
          fit: BoxFit.contain,
          alignment: Alignment.centerLeft,
        ),
      ),
    );
  }

  // Widget _buildProfile() {
  //   return Consumer<ProfileProvider>(
  //     builder: (context, provider, _,) {
  //       final profile = provider.profile;
  //       final photo = profile?.profilePhoto;
  //
  //       return Row(
  //         children: [
  //           const SizedBox(width: 12),
  //
  //           GestureDetector(
  //             onTap: () {
  //               NavigationService.push(const ProfileScreen());
  //             },
  //             child: CircleAvatar(
  //               radius: 18,
  //               backgroundImage:
  //               photo != null && photo.isNotEmpty ? NetworkImage(photo) : const AssetImage(
  //                 AppAssets.userColor,
  //               ),
  //             ),
  //           ),
  //
  //           const SizedBox(width: 10),
  //
  //           Flexible(
  //             child: Column(
  //               crossAxisAlignment:
  //               CrossAxisAlignment.start,
  //               mainAxisSize: MainAxisSize.min,
  //               children: [
  //                 CustomTextRow(
  //                   title: 'Hello ',
  //                   value:
  //                   '${profile?.fullName ?? 'User'} 👋',
  //                   titleFontSize: 15,
  //                   valueFontSize: 15,
  //                   titleWeight:
  //                   FontWeight.w700,
  //                   valueWeight:
  //                   FontWeight.w700,
  //                   valueStyle:
  //                   FontStyle.italic,
  //                 ),
  //
  //                 const SizedBox(height: 2),
  //
  //                 const CustomText(
  //                   text: "Let’s Make a Bid!",
  //                   fontSize: 13,
  //                   fontStyle:
  //                   FontStyle.italic,
  //                   fontWeight:
  //                   FontWeight.w400,
  //                 ),
  //               ],
  //             ),
  //           ),
  //         ],
  //       );
  //     },
  //   );
  // }

  Widget _buildCartButton() {
    return ValueListenableBuilder<Box<CartItem>>(
      valueListenable: cartBox.listenable(),
      builder: (context, box, _) {
        final itemCount = box.length;

        return InkWell(
          onTap: () {
            if (_checkLogin()) return;

            NavigationService.push(
              const YourBag(),
            );
          },
          borderRadius: BorderRadius.circular(30),
          child: SizedBox(
            width: 40,
            height: 40,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Center(
                  child: Image.asset(
                    AppAssets.cart,
                    height: 24,
                    width: 24,
                  ),
                ),

                if (itemCount > 0)
                  Positioned(
                    top: 0,
                    right: -2,
                    child: Container(
                      constraints: const BoxConstraints(
                        minWidth: 18,
                        minHeight: 18,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: appWhite,
                          width: 1.5,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          itemCount > 99 ? '99+' : '$itemCount',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            height: 1,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Widget _buildCartButton() {
  //   return InkWell(
  //     onTap: () {
  //       if (_checkLogin()) return;
  //       NavigationService.push(const YourBag());
  //     },
  //     borderRadius: BorderRadius.circular(30),
  //     child: Image.asset(
  //       AppAssets.cart,
  //       height: 24,
  //       width: 24,
  //     ),
  //   );
  // }

  Widget _buildNotificationButton() {
    return InkWell(
      onTap: () {
        if (_checkLogin()) return;
        NavigationService.push(const NotificationScreen());
      },
      splashColor: Colors.transparent,
      borderRadius: BorderRadius.circular(30),
      child: Container(
        width: 40,
        height: 40,
        decoration: const BoxDecoration(
          color: primaryColor,
          shape: BoxShape.circle,
        ),
        child: Center(
          child: Image.asset(
            AppAssets.notificationIcon,
            height: 24,
            width: 24,
          ),
        ),
      ),
    );
  }
}