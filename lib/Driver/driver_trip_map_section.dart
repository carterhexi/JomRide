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

  @override
  Widget build(BuildContext context) {
    final bounds = _createBounds(pickupLatLng, dropoffLatLng);

    return Container(
      width: double.infinity,
      height: 220,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            blurRadius: 8,
            color: Colors.black12,
            offset: Offset(0, 3),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: GoogleMap(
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
          Polyline(
            polylineId: const PolylineId('route_line'),
            points: [pickupLatLng, dropoffLatLng],
            width: 4,
          ),
        },
        onMapCreated: (controller) async {
          await controller.animateCamera(
            CameraUpdate.newLatLngBounds(bounds, 50),
          );
        },
        myLocationButtonEnabled: false,
        zoomControlsEnabled: false,
        mapToolbarEnabled: false,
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