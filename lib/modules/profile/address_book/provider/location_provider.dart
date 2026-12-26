import 'dart:convert';
import 'dart:ui' as ui;
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:permission_handler/permission_handler.dart';
import '../../../../core/common/toaster.dart';
import '../../../../core/constant/app_assets.dart';
import '../model/place_suggestion_model.dart';

class LocationProvider with ChangeNotifier {
  final controller = TextEditingController();

  LatLng? tempLatLng;

  GoogleMapController? _mapController;
  GoogleMapController? get mapController => _mapController;

  set mapController(value) {
    _mapController = value;
    notifyListeners();
  }

  BitmapDescriptor? customIcon;
  LatLng _currentLatLng = const LatLng(53.350140, -6.266155);

  LatLng _markedLatLng = const LatLng(53.350140, -6.266155);
  LatLng get markedLatLng => _markedLatLng;

  List<PlaceSuggestionsModel> _suggestPlace = [];
  List<PlaceSuggestionsModel> get suggestPlace => _suggestPlace;

  void clearSuggested() {
    if (suggestPlace.isNotEmpty) {
      _suggestPlace.clear();
    }
    controller.clear();
    notifyListeners();
  }

  String _currentAddress = "";
  String get currentAddress => _currentAddress;
  set currentAddress(value) {
    _currentAddress = value;
    notifyListeners();
  }

  set markedLatLng(value) {
    _markedLatLng = value;
    _pickedMarker = Marker(
      markerId: const MarkerId("picked_location"),
      position: _markedLatLng,
      draggable: true,

      icon: customIcon ?? BitmapDescriptor.defaultMarker,
      infoWindow: const InfoWindow(title: "Selected Location"),
    );
    notifyListeners();
  }

  LatLng get currentLatLng => _currentLatLng;

  set currentLatLng(value) {
    _currentLatLng = value;

    notifyListeners();
  }

  Future<void> updateAddressFromTemp() async {
    if (tempLatLng != null) {
      final address = await getAddressFromLatLng(
        tempLatLng!.latitude,
        tempLatLng!.longitude,
      );
      currentAddress = address;
      notifyListeners();
    }
  }

  void updateTempLatLng(LatLng latLng) {
    tempLatLng = latLng;
    markedLatLng = latLng;
    notifyListeners();
  }

  Marker? _pickedMarker;
  Marker? get pickedMarker => _pickedMarker;

  Future<BitmapDescriptor> getResizedMarkerIcon(
      String assetPath,
      int width,
      ) async {
    final ByteData byteData = await rootBundle.load(assetPath);
    final codec = await ui.instantiateImageCodec(
      byteData.buffer.asUint8List(),
      targetWidth: width,
    );
    final frame = await codec.getNextFrame();
    final ui.Image image = frame.image;
    final ByteData? resizedData = await image.toByteData(
      format: ui.ImageByteFormat.png,
    );

    return BitmapDescriptor.fromBytes(resizedData!.buffer.asUint8List());
  }

  Future<void> setMarkers() async {
    customIcon = await getResizedMarkerIcon(AppAssets.lock, 70);
    _pickedMarker = Marker(
      markerId: const MarkerId("picked_location"),
      position: _markedLatLng,
      draggable: true,
      icon: customIcon ?? BitmapDescriptor.defaultMarker,
      infoWindow: const InfoWindow(title: "Selected Location"),
    );
    notifyListeners();
  }

  Future<bool> handleLocationPermission() async {
    final bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      ToastUtil.showToast(
        "Please enable location services (GPS) to use this feature.",
      );
      return false;
    }

    PermissionStatus permission = await Permission.location.status;

    if (permission == PermissionStatus.denied ||
        permission == PermissionStatus.permanentlyDenied) {
      permission = await Permission.location.request();
    }

    if (permission == PermissionStatus.permanentlyDenied) {
      ToastUtil.showToast(
        "Location permission is permanently denied. Please enable it from settings.",
      );
      return false;
    }

    if (permission != PermissionStatus.granted) {
      ToastUtil.showToast("Location permission is not granted");
      return false;
    }
    return true;
  }

  Future<LatLng?> getCurrentLatLng() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return null;

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        permission = await Geolocator.requestPermission();
        if (permission != LocationPermission.always &&
            permission != LocationPermission.whileInUse) {
          return null;
        }
      }

      final Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      return LatLng(position.latitude, position.longitude);
    } catch (e) {
      if (kDebugMode) {
        print("Error getting current location: $e");
      }
      return null;
    }
  }

  Future<void> getCurrentLocation() async {
    final response = await getCurrentLatLng();
    markedLatLng = response;
    if (response != null) {
      currentLatLng = response;
      markedLatLng = response;
      final address = await getAddressFromLatLng(
        response.latitude,
        response.longitude,
      );
      currentAddress = address;
    } else {
      ToastUtil.showToast("Unable to get current Location");
    }
  }

  Future<String> getAddressFromLatLng(double latitude, double longitude) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        latitude,
        longitude,
      );

      if (placemarks.isNotEmpty) {
        final Placemark place = placemarks.first;

        return '${place.name}, ${place.subLocality}, ${place.locality}, ${place.administrativeArea}, ${place.country}';
      } else {
        return "No address available";
      }
    } catch (e) {
      if (kDebugMode) {
        print(e);
      }
      return "Error fetching address";
    }
  }

  Future<List<Location>> searchAddress(String address) async {
    try {
      List<Location> locations = await locationFromAddress(address);
      if (kDebugMode) {
        print(locations);
      }
      return locations;
    } catch (e) {
      if (kDebugMode) {
        print("Error: $e");
      }
      return [];
    }
  }

  Future<List<PlaceSuggestionsModel>> fetchPlaceSuggestions(
      String query,
      ) async {
    final endpoint =
        'https://maps.googleapis.com/maps/api/place/autocomplete/json?input=$query&key=${"AIzaSyDTqsRLPVAa5szoM4bH0OuHJ_ZJEneFbK8"}';
    try {
      final response = await http.get(Uri.parse(endpoint));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final predictions = data['predictions'] as List<dynamic>;

        List<String> suggestions = [];
        List<String> titles = [];
        List<String> ids = [];

        for (var prediction in predictions) {
          suggestions.add(prediction['description']);
          titles.add(prediction['structured_formatting']['main_text']);
          ids.add(prediction['place_id']);
        }

        _suggestPlace =
            predictions
                .map((item) => PlaceSuggestionsModel.fromJson(item))
                .toList();
        return _suggestPlace;
      }
      return [];
    } catch (e) {
      debugPrint('Error fetching place suggestions: $e');
      return [];
    }
  }

  // todo  Fetch place coordinates when a place is selected
  Future<LatLng?> fetchPlaceCoordinates(value) async {
    String placeId = value;
    const detailsEndpoint =
        'https://maps.googleapis.com/maps/api/place/details/json';

    try {
      final response = await http.get(
        Uri.parse(
          '$detailsEndpoint?place_id=$placeId&key=${"AIzaSyDTqsRLPVAa5szoM4bH0OuHJ_ZJEneFbK8"}',
        ),
      );
      if (kDebugMode) {
        print(
          'end point of $detailsEndpoint?place_id=$placeId&key=${"AIzaSyDTqsRLPVAa5szoM4bH0OuHJ_ZJEneFbK8"}',
        );
      }

      if (response.statusCode == 200) {
        final result = json.decode(response.body)['result'];
        final location = result['geometry']['location'];
        final coordinates = LatLng(location['lat'], location['lng']);
        // print(coordinates);
        return coordinates;
      } else {
        debugPrint('Failed to load place coordinates');
        return null;
      }
    } catch (e) {
      debugPrint('Error fetching place details: $e');
      return null;
    }
  }

  void moveToCurrentandSelectedLocation({LatLng? latlng}) async {
    markedLatLng = latlng ?? currentLatLng;
    mapController!.animateCamera(
      CameraUpdate.newLatLng(latlng ?? currentLatLng),
    );
  }

  bool _isAvailable = false;
  bool get isAvailable => _isAvailable;

  set isAvailable(value) {
    _isAvailable = value;
    notifyListeners();
  }

}