import 'package:Galleria/core/services/navigation_service.dart';
import 'package:Galleria/core/utils/provider_ref.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:location/location.dart' as loc;
import '../../../../core/constant/colors.dart';
import '../../../../core/widgets/custom_appbar.dart';
import '../../../../core/widgets/custom_buttons.dart';
import '../../../../core/widgets/custom_statusbar_screen.dart';
import '../../../../core/widgets/customtext_fields.dart';
import '../../../profile/address_book/widgets/map_preview_card.dart';
import '../add_fields/add_address_fields.dart';

class AddAddress extends StatefulWidget {
  const AddAddress({super.key});

  @override
  State<AddAddress> createState() => _AddAddressState();
}

class _AddAddressState extends State<AddAddress> {
  double? latitude;
  double? longitude;
  bool isLoading = true;
  GoogleMapController? _mapController;

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  void _updateLocation(double lat, double lng) {
    setState(() {
      latitude = lat;
      longitude = lng;
    });
    _mapController?.animateCamera(
      CameraUpdate.newLatLng(LatLng(lat, lng)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return CustomStatusbarScreen(
      navigationColor: appWhite,
      child: Scaffold(
        backgroundColor: appWhite,
        appBar: const CustomAppBar(
          title: "Add Address",
        ),
        body: isLoading
            ? const Center(child: CustomProgressIndicator())
            : Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Column(
            children: [
              MapFilterRow(
                onLocationSelected: (latLng) {
                  _updateLocation(latLng.latitude, latLng.longitude);
                },
                onMyLocationTap: () {
                  _getCurrentLocation();
                },
              ),
              const SizedBox(height: 12),
              Expanded(
                child: MapPreviewCard(
                  lat: latitude!,
                  lng: longitude!,
                  onMapCreated: (controller) {
                    _mapController = controller;
                  },
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: _bottomBar(),
      ),
    );
  }

  Widget _bottomBar() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: AppButton(
          textColor: themeBlack,
          backgroundColor: primaryColor,
          text: "Add Address",
          onTap: () {
            if (latitude != null && longitude != null) {
              locationProvider().clearSuggested();
              NavigationService.pushReplacement(AddAddressFields(
                lat: latitude!,
                long: longitude!,
              ),);
            }
          },
        ),
      ),
    );
  }

  Future<void> _getCurrentLocation() async {
    loc.Location location = loc.Location();

    bool serviceEnabled = await location.serviceEnabled();
    if (!serviceEnabled) {
      serviceEnabled = await location.requestService();
      if (!serviceEnabled) return;
    }

    loc.PermissionStatus permissionGranted = await location.hasPermission();
    if (permissionGranted == loc.PermissionStatus.denied) {
      permissionGranted = await location.requestPermission();
      if (permissionGranted != loc.PermissionStatus.granted) return;
    }

    final locationData = await location.getLocation();

    if (mounted) {
      _updateLocation(locationData.latitude, locationData.longitude);
      setState(() {
        isLoading = false;
      });
    }
  }
}


