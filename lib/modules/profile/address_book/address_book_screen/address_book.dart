import 'package:Galleria/core/widgets/custom_statusbar_screen.dart';
import 'package:Galleria/modules/profile/address_book/add_address/add_address.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constant/colors.dart';
import '../../../../core/services/navigation_service.dart';
import '../../../../core/widgets/custom_appbar.dart';
import '../../../../core/widgets/custom_buttons.dart';
import '../add_fields/add_address_fields.dart';
import '../model/address_model.dart';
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

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AddressProvider>(
        context,
        listen: false,
      ).fetchUserAddresses();
    });
  }

  @override
  Widget build(BuildContext context) {
    return CustomStatusbarScreen(
      navigationColor: appWhite,
      child: Scaffold(
        backgroundColor: appWhite,
        appBar: const CustomAppBar(
          title: "Address Book",
        ),
        body: Consumer<AddressProvider>(
          builder: (context, provider, child) {
            final billingAddress =
                provider.userAddressResponse.data?.billingAddress;

            final deliveryAddresses =
                provider.userAddressResponse.data?.addresses ?? [];

            if (provider.isLoading) {
              return const Center(
                child: CustomProgressIndicator(),
              );
            }

            if (billingAddress == null && deliveryAddresses.isEmpty) {
              return const Center(
                child: Text("No Address Found"),
              );
            }

            return ListView(
              padding: const EdgeInsets.only(
                top: 16,
                bottom: 20,
              ),
              children: [

                _buildSectionHeading("Billing Address"),

                if (billingAddress != null)
                  _buildAddressTile(
                    context: context,
                    provider: provider,
                    address: billingAddress,
                    isBilling: true,
                  )
                else
                  _buildEmptyAddress("No Billing Address Found"),

                const SizedBox(height: 20),

                _buildSectionHeading("Delivery Address"),

                if (deliveryAddresses.isNotEmpty)
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: deliveryAddresses.length,
                    separatorBuilder: (_, index) =>
                    const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final address = deliveryAddresses[index];

                      return _buildAddressTile(
                        context: context,
                        provider: provider,
                        address: address,
                        isBilling: false,
                      );
                    },
                  )
                else
                  _buildEmptyAddress("No Delivery Address Found"),
              ],
            );
          },
        ),
        bottomNavigationBar: _bottomBar(),
      ),
    );
  }


  Widget _buildSectionHeading(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 12,
      ),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: themeBlack,
        ),
      ),
    );
  }


  Widget _buildEmptyAddress(String message) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 12,
      ),
      child: Text(
        message,
        style: TextStyle(
          fontSize: 13,
          color: Colors.grey.shade500,
        ),
      ),
    );
  }

  Widget _buildAddressTile({
    required BuildContext context,
    required AddressProvider provider,
    required Address address,
    bool isBilling = false,
  }) {
    final isSelected = provider.selectedAddress?.id == address.id;

    return InkWell(
      onTap: () {
        provider.selectAddress(address);
      },
      child: Container(
        color: isSelected ? Colors.grey.shade100 : Colors.transparent,
        padding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: Colors.black,
              child: Icon(
                address.addressType == "work"
                    ? Icons.work
                    : Icons.home,
                size: 18,
                color: Colors.white,
              ),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    address.addressType?.toUpperCase() ?? "",
                    style: const TextStyle(
                      fontSize: 13,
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
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),


            _buildAddressMenu(
              context: context,
              address: address,
              isBilling: isBilling,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddressMenu({
    required BuildContext context,
    required Address address,
    required bool isBilling,
  }) {
    return SizedBox(
      width: 32,
      height: 32,
      child: PopupMenuButton<String>(
        tooltip: '',
        icon: const Icon(
          Icons.more_vert,
          size: 20,
        ),
        iconSize: 20,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(
          minWidth: 32,
          minHeight: 32,
        ),
        position: PopupMenuPosition.under,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        elevation: 4,
        color: Colors.white,

        onSelected: (value) async {
          if (value == 'Edit') {
            NavigationService.push(
              AddAddressFields(
                lat: address.coordinates != null &&
                    address.coordinates!.isNotEmpty
                    ? address.coordinates![0]
                    : 0.0,
                long: address.coordinates != null &&
                    address.coordinates!.length > 1
                    ? address.coordinates![1]
                    : 0.0,
                address: address,
              ),
            );
          }

          if (value == 'Delete' && !isBilling) {
            final confirm = await showDialog<bool>(
              context: context,
              builder: (context) {
                return AlertDialog(
                  backgroundColor: Colors.white,
                  title: const Text("Delete Address"),
                  content: const Text(
                    "Are you sure you want to delete this address?",
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text(
                        "Cancel",
                        style: TextStyle(
                          color: Colors.black54,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text(
                        "Delete",
                        style: TextStyle(
                          color: themeRed,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                );
              },
            );

            if (confirm == true && context.mounted) {
              context.read<AddressProvider>().deleteUserAddress(
                context: context,
                id: address.id ?? "",
              );
            }
          }
        },

        itemBuilder: (context) {
          return [
            PopupMenuItem(
              value: 'Edit',
              height: 30,
              child: Row(
                children: [
                  Icon(
                    Icons.edit,
                    size: 18,
                    color: Colors.blue.shade600,
                  ),
                  const SizedBox(width: 10),
                  const Text('Edit'),
                ],
              ),
            ),

            if (!isBilling) ...[
              const PopupMenuDivider(),
              const PopupMenuItem(
                value: 'Delete',
                height: 30,
                child: Row(
                  children: [
                    Icon(
                      Icons.delete,
                      size: 18,
                      color: themeRed,
                    ),
                    SizedBox(width: 10),
                    Text(
                      'Delete',
                      style: TextStyle(color: themeRed),
                    ),
                  ],
                ),
              ),
            ],
          ];
        },
      ),
    );
  }


  Widget _bottomBar() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 10,
        ),
        child: AppButton(
          textColor: themeBlack,
          backgroundColor: primaryColor,
          text: "Add Address",
          onTap: () {
            NavigationService.push(AddAddress());
          },
        ),
      ),
    );
  }
}
