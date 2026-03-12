import 'package:Galleria/core/common/navigation.dart';
import 'package:Galleria/modules/Profile/Address%20Book/Add%20Address/add_address.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constant/colors.dart';
import '../../../../core/widgets/custom_back_buttons.dart';
import '../../../../core/widgets/custom_buttons.dart';
import '../provider/address_provider.dart';

class AddressBook extends StatefulWidget {
  const AddressBook({super.key});

  @override
  State<AddressBook> createState() => _AddressBookState();
}

class _AddressBookState extends State<AddressBook> {

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      Provider.of<AddressProvider>(context, listen: false)
          .fetchUserAddresses();
    });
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
        title: const Text("Address Book",
          style: TextStyle(fontSize: 18,fontWeight: FontWeight.w400,color: Colors.black),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: Consumer<AddressProvider>(
              builder: (context, provider, child) {
                final addressList = provider.userAddressResponse.data ?? [];

                if (addressList.isEmpty) {
                  return const Center(child: Text("No Address Found"));
                }

                return ListView.separated(
                  itemCount: addressList.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final address = addressList[index];
                    final isSelected = provider.selectedAddress?.id == address.id;

                    return InkWell(
                      onTap: () {
                        provider.selectAddress(address);
                      },
                      child: Container(
                        color: isSelected ? Colors.grey.shade100 : Colors.transparent,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [

                            Column(
                              children: [
                                CircleAvatar(
                                  radius: 16,
                                  backgroundColor: Colors.black,
                                  child: Icon(
                                    address.addressType == "work"
                                        ? Icons.work
                                        : Icons.home,
                                    size: 16,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 6), Text( "23 Km", style: TextStyle( fontSize: 12, color: Colors.grey.shade500), ),
                              ],
                            ),

                            const SizedBox(width: 12),

                            /// Address Text
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    address.addressType?.toUpperCase() ?? "",
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "${address.addressLine1 ?? ''}, "
                                        "${address.addressLine2 ?? ''}, "
                                        "${address.locality ?? ''} - "
                                        "${address.pincode ?? ''}",
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            /// Menu
                            PopupMenuButton<String>(
                              icon: const Icon(Icons.more_vert, size: 18),
                              padding: EdgeInsets.zero,
                              onSelected: (value) {
                                if (value == 'Edit') {
                                  // TODO: Edit Address
                                } else if (value == 'Delete') {
                                  // TODO: Delete Address
                                }
                              },
                              itemBuilder: (context) => const [
                                PopupMenuItem(
                                  value: 'Edit',
                                  child: Text('Edit'),
                                ),
                                PopupMenuItem(
                                  value: 'Delete',
                                  child: Text('Delete'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),

      ],
      ),
      bottomNavigationBar: _bottomBar(),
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
          text:  "Add Address",
          onTap: () {
            changeScreen(context, AddAddress());
          },
        ),
      ),
    );
  }
}

// class AddressItem {
//   final IconData icon;
//   final String title;
//   final String address;
//   final String time;
//
//   AddressItem({
//     required this.icon,
//     required this.title,
//     required this.address,
//     required this.time,
//   });
// }
// final List<AddressItem> addressList = [
//   AddressItem(
//     icon: Icons.home,
//     title: "Home",
//     address: "2nd floor, Tower A, C271, C Block, sector 63, Noida, Uttar Pradesh",
//     time: "22 min",
//   ),
//   AddressItem(
//     icon: Icons.business,
//     title: "Office",
//     address: "2nd floor, Tower A, C271, C Block, sector 63, Noida, Uttar Pradesh",
//     time: "22 min",
//   ),
//   AddressItem(
//     icon: Icons.location_on,
//     title: "Others",
//     address: "2nd floor, Tower A, C271, C Block, sector 63, Noida, Uttar Pradesh",
//     time: "22 min",
//   ),
// ];
