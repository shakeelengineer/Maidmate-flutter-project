
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_maps_flutter_android/google_maps_flutter_android.dart';
import 'package:google_maps_flutter_platform_interface/google_maps_flutter_platform_interface.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:maidmate/Caregiver_member/homescreen.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'Homescreen.dart';
import '../Admin/admin_home_screen.dart';

// MapController class moved to top-level
class MapController extends GetxController {
  late GoogleMapController mapController;
  final Rx<LatLng> currentPosition = LatLng(33.6844, 73.0479).obs;
  final RxString suggestedLocation = 'Getting your location...'.obs;
  final RxDouble searchRadius = 20.0.obs;
  final RxBool isLoadingLocation = false.obs;
  bool isMapReady = false;
  final String mapStyle = '''
    [
      {
        "featureType": "poi",
        "elementType": "labels",
        "stylers": [
          { "visibility": "off" }
        ]
      },
      {
        "featureType": "transit",
        "elementType": "labels",
        "stylers": [
          { "visibility": "off" }
        ]
      }
    ]
  ''';

  @override
  void onInit() {
    super.onInit();
    // Pre-request location permission to avoid delays during map creation
    requestPermission();
  }

  void onMapCreated(GoogleMapController controller) async {
    try {
      mapController = controller;
      isMapReady = true;

      // Apply custom map style to reduce Flogger warnings
      await controller.setMapStyle(mapStyle);
      await useCurrentLocation();
    } catch (e) {
      print('Error in onMapCreated: $e');
      Get.snackbar("Map Error", "Failed to initialize map: ${e.toString()}");
    }
  }

  Future<void> requestPermission() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.deniedForever) {
      Get.snackbar(
        "Permission Denied",
        "Location permission permanently denied",
      );
    }
  }

  Future<void> useCurrentLocation() async {
    try {
      isLoadingLocation.value = true;
      suggestedLocation.value = 'Getting your location...';

      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      LatLng pos = LatLng(position.latitude, position.longitude);
      currentPosition.value = pos;

      List<Placemark> placemarks = await placemarkFromCoordinates(
        pos.latitude,
        pos.longitude,
      );

      if (placemarks.isNotEmpty) {
        Placemark place = placemarks.first;
        String locationName = '';

        if (place.name != null && place.name!.isNotEmpty) {
          locationName += place.name!;
        }
        if (place.locality != null && place.locality!.isNotEmpty) {
          locationName += locationName.isEmpty ? place.locality! : ', ${place.locality!}';
        }
        if (place.administrativeArea != null && place.administrativeArea!.isNotEmpty) {
          locationName += locationName.isEmpty ? place.administrativeArea! : ', ${place.administrativeArea!}';
        }

        suggestedLocation.value = locationName.isEmpty ? 'Current Location' : locationName;
      } else {
        suggestedLocation.value = 'Current Location';
      }

      if (isMapReady) {
        mapController.animateCamera(CameraUpdate.newLatLngZoom(pos, 14));
      }
    } catch (e) {
      suggestedLocation.value = 'Location unavailable';
      Get.snackbar("Error", "Failed to get current location: ${e.toString()}");
    } finally {
      isLoadingLocation.value = false;
    }
  }

  Future<void> searchAndNavigate(String placeName) async {
    if (placeName.trim().isEmpty) {
      Get.snackbar("Empty Search", "Please enter a location.");
      return;
    }

    try {
      List<Location> locations = await locationFromAddress(placeName);
      if (locations.isNotEmpty) {
        Location loc = locations.first;
        LatLng newPosition = LatLng(loc.latitude, loc.longitude);
        currentPosition.value = newPosition;

        if (isMapReady) {
          mapController.animateCamera(
            CameraUpdate.newLatLngZoom(newPosition, 14),
          );
          Get.snackbar("Location Found", "Moved to $placeName");
        } else {
          Get.snackbar("Map not ready", "Try again in a moment.");
        }

        // Update the suggested location with the searched place
        await updateAddressFromLatLng();
      } else {
        Get.snackbar("Not Found", "Could not find: $placeName");
      }
    } catch (e) {
      Get.snackbar("Error", "Search failed: ${e.toString()}");
    }
  }

  Future<void> updateAddressFromLatLng() async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        currentPosition.value.latitude,
        currentPosition.value.longitude,
      );

      if (placemarks.isNotEmpty) {
        Placemark place = placemarks.first;
        String locationName = '';

        if (place.name != null && place.name!.isNotEmpty) {
          locationName += place.name!;
        }
        if (place.locality != null && place.locality!.isNotEmpty) {
          locationName += locationName.isEmpty ? place.locality! : ', ${place.locality!}';
        }
        if (place.administrativeArea != null && place.administrativeArea!.isNotEmpty) {
          locationName += locationName.isEmpty ? place.administrativeArea! : ', ${place.administrativeArea!}';
        }

        suggestedLocation.value = locationName.isEmpty ? 'Current Location' : locationName;
      }
    } catch (e) {
      print('Error updating address: $e');
    }
  }
}

// SetLocation class with role parameter
class SetLocation extends StatefulWidget {
  final String? role;

  const SetLocation({Key? key, this.role}) : super(key: key);

  @override
  State<SetLocation> createState() => _SetLocationState();
}

class _SetLocationState extends State<SetLocation> {
  final MapController mapController = Get.put(MapController());
  final TextEditingController searchController = TextEditingController();
  final supabase = Supabase.instance.client;
  bool _isLoading = false;
  bool mapInitialized = false;

  Future<void> _saveLocation() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final user = supabase.auth.currentUser;
      if (user != null) {
        // Save location to database with coordinates
        await supabase.from('maidmate').upsert({
          'user_id': user.id,
          'address': mapController.suggestedLocation.value,
          'latitude': mapController.currentPosition.value.latitude,
          'longitude': mapController.currentPosition.value.longitude,
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Location saved successfully'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );

        // Navigate to appropriate homescreen based on role
        _navigateToHomeScreen();
      }
    } catch (e) {
      SnackBar mySnackBar = SnackBar(
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        content: Text('Location saved,Tap Next  ',style: TextStyle(color: Colors.black54),),
        action: SnackBarAction(
          textColor: Colors.white,
          label:'Next',
          onPressed: () {
            _navigateToHomeScreen();
          },
        ),
      );
      ScaffoldMessenger.of(context).showSnackBar(mySnackBar);
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _skipLocation() {
    _navigateToHomeScreen();
  }

  void _navigateToHomeScreen() {
    // Navigate based on role
    if (widget.role == 'house_owner') {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => HomeScreen()),
      );
    } else if (widget.role == 'caregiver') {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => homescreen()),
      );
    } else if (widget.role == 'admin') {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => AdminHomeScreen()),
      );
    } else {
      // Default to family member homescreen
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => HomeScreen()),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    // Initialize map configuration early
    if (defaultTargetPlatform == TargetPlatform.android) {
      final GoogleMapsFlutterPlatform mapsImplementation =
          GoogleMapsFlutterPlatform.instance;
      if (mapsImplementation is GoogleMapsFlutterAndroid) {
        mapsImplementation.useAndroidViewSurface = true;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color(0xFF172A6A),
        automaticallyImplyLeading: false,
        title: const Text(
          'Set your Location',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Map Container with improved styling
              Container(
                height: 280,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Obx(
                        () => GoogleMap(
                      initialCameraPosition: CameraPosition(
                        zoom: 15,
                        target: mapController.currentPosition.value,
                      ),
                      markers: {
                        Marker(
                          markerId: const MarkerId("_currentLocation"),
                          icon: BitmapDescriptor.defaultMarker,
                          position: mapController.currentPosition.value,
                        ),
                      },
                      onMapCreated: (controller) {
                        if (!mapInitialized) {
                          mapInitialized = true;
                          mapController.onMapCreated(controller);
                        }
                      },
                      myLocationEnabled: true,
                      myLocationButtonEnabled: true,
                      zoomControlsEnabled: true,
                      mapToolbarEnabled: true,
                      liteModeEnabled: false,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Search TextField with improved styling
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: TextField(
                  controller: searchController,
                  decoration: InputDecoration(
                    hintText: 'Search location here...',
                    hintStyle: TextStyle(color: Colors.grey[400]),
                    prefixIcon: Icon(Icons.search, color: Colors.grey[600]),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.all(16),
                  ),
                  onSubmitted: (value) {
                    mapController.searchAndNavigate(value);
                    searchController.clear();
                  },
                ),
              ),

              const SizedBox(height: 24),

              // Section Title
              const Text(
                'Suggested Location',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF172A6A),
                ),
              ),

              const SizedBox(height: 12),

              // Current Location Card with improved styling
              Obx(
                    () => GestureDetector(
                  onTap: () {
                    mapController.useCurrentLocation();
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Colors.yellow, Colors.orangeAccent],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.orange.withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: mapController.isLoadingLocation.value
                                ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                                : const Icon(
                              Icons.my_location,
                              color: Colors.black87,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Use Current Location',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black87,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  mapController.suggestedLocation.value,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.white.withOpacity(0.9),
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.arrow_forward_ios,
                            color: Colors.black87,
                            size: 16,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Search Radius Section
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.radar,
                          color: const Color(0xFF172A6A),
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Search Radius',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF172A6A),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'See service providers within this distance',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Obx(
                          () => Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${mapController.searchRadius.value.round()} km',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF172A6A),
                                ),
                              ),
                              Text(
                                '0 km                    100 km',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[500],
                                ),
                              ),
                            ],
                          ),
                          SliderTheme(
                            data: SliderTheme.of(context).copyWith(
                              activeTrackColor: const Color(0xFF172A6A),
                              inactiveTrackColor: Colors.grey[300],
                              thumbColor: const Color(0xFF172A6A),
                              overlayColor: const Color(0xFF172A6A).withOpacity(0.1),
                              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
                              overlayShape: const RoundSliderOverlayShape(overlayRadius: 20),
                            ),
                            child: Slider(
                              value: mapController.searchRadius.value,
                              max: 100,
                              divisions: 10,
                              onChanged: (double value) {
                                mapController.searchRadius.value = value;
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _saveLocation,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF172A6A),
                        foregroundColor: Colors.white,
                        elevation: 2,
                        shadowColor: const Color(0xFF172A6A).withOpacity(0.3),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                          : const Text(
                        'Save Location',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Skip Button
              Center(
                child: TextButton(
                  onPressed: _skipLocation,
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.grey[600],
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  ),
                  child: const Text(
                    'Skip for now',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}