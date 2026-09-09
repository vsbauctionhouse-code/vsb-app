import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class MapPreviewCard extends StatelessWidget {
  final double lat;
  final double lng;
  final Function(GoogleMapController)? onMapCreated;

  const MapPreviewCard({
    super.key,
    required this.lat,
    required this.lng,
    this.onMapCreated,
  });

  @override
  Widget build(BuildContext context) {
    final LatLng location = LatLng(lat, lng);

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: GoogleMap(
        initialCameraPosition: CameraPosition(target: location, zoom: 14),
        onMapCreated: onMapCreated,
        zoomControlsEnabled: false,
        mapToolbarEnabled: false,
        myLocationButtonEnabled: false,
        markers: {
          Marker(
            markerId: const MarkerId("location"),
            position: location,
          ),
        },
      ),
    );
  }
}