import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class DriverTripMapSection extends StatelessWidget {
  final LatLng pickupLatLng;
  final LatLng dropoffLatLng;

  const DriverTripMapSection({
    super.key,
    required this.pickupLatLng,
    required this.dropoffLatLng,
  });

  static const primary = Color(0xFF2563EB);
  static const secondary = Color(0xFF4F46E5);
  static const accent = Color(0xFF06B6D4);
  static const dark = Color(0xFF334155);

  @override
  Widget build(BuildContext context) {
    final bounds = _createBounds(pickupLatLng, dropoffLatLng);

    return Container(
      width: double.infinity,
      height: 270,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            blurRadius: 12,
            color: Color(0x14000000),
            offset: Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: LatLng(
                (pickupLatLng.latitude + dropoffLatLng.latitude) / 2,
                (pickupLatLng.longitude + dropoffLatLng.longitude) / 2,
              ),
              zoom: 13,
            ),
            markers: {
              Marker(
                markerId: const MarkerId('pickup'),
                position: pickupLatLng,
                infoWindow: const InfoWindow(title: 'Pickup'),
              ),
              Marker(
                markerId: const MarkerId('dropoff'),
                position: dropoffLatLng,
                infoWindow: const InfoWindow(title: 'Drop-off'),
              ),
            },
            polylines: {
              const Polyline(
                polylineId: PolylineId('route_line'),
                color: primary,
                width: 5,
                startCap: Cap.roundCap,
                endCap: Cap.roundCap,
                jointType: JointType.round,
                geodesic: true,
              ).copyWith(
                pointsParam: [pickupLatLng, dropoffLatLng],
              ),
            },
            onMapCreated: (controller) async {
              await Future.delayed(const Duration(milliseconds: 250));
              await controller.animateCamera(
                CameraUpdate.newLatLngBounds(bounds, 50),
              );
            },
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            mapToolbarEnabled: false,
            compassEnabled: false,
          ),

          /// Top badge
          Positioned(
            top: 14,
            left: 14,
            right: 14,
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.96),
                    borderRadius: BorderRadius.circular(999),
                    boxShadow: const [
                      BoxShadow(
                        blurRadius: 8,
                        color: Color(0x12000000),
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.route,
                        size: 16,
                        color: primary,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Trip Route',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: dark,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.96),
                    borderRadius: BorderRadius.circular(999),
                    boxShadow: const [
                      BoxShadow(
                        blurRadius: 8,
                        color: Color(0x12000000),
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.local_taxi,
                        size: 16,
                        color: secondary,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'Active',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: dark,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          /// Bottom legend
          Positioned(
            left: 14,
            right: 14,
            bottom: 14,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 10,
              ),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.96),
                borderRadius: BorderRadius.circular(16),
                boxShadow: const [
                  BoxShadow(
                    blurRadius: 8,
                    color: Color(0x12000000),
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: const Row(
                children: [
                  _LegendDot(color: accent),
                  SizedBox(width: 8),
                  Text(
                    'Pickup',
                    style: TextStyle(
                      fontSize: 13,
                      color: dark,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(width: 18),
                  _LegendDot(color: secondary),
                  SizedBox(width: 8),
                  Text(
                    'Drop-off',
                    style: TextStyle(
                      fontSize: 13,
                      color: dark,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  LatLngBounds _createBounds(LatLng a, LatLng b) {
    final southWest = LatLng(
      a.latitude < b.latitude ? a.latitude : b.latitude,
      a.longitude < b.longitude ? a.longitude : b.longitude,
    );

    final northEast = LatLng(
      a.latitude > b.latitude ? a.latitude : b.latitude,
      a.longitude > b.longitude ? a.longitude : b.longitude,
    );

    return LatLngBounds(
      southwest: southWest,
      northeast: northEast,
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;

  const _LegendDot({
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }
}