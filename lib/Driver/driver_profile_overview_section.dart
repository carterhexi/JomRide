import 'package:flutter/material.dart';
import 'driver_profile_widgets.dart';

class DriverProfileOverviewSection extends StatelessWidget {
  final String displayName;
  final double rating;
  final int totalTrips;
  final String displayVehicle;
  final String displayPlateNumber;
  final String displayColor;
  final String displayWorkingArea;
  final bool isOnline;
  final String profileImageUrl;
  final VoidCallback onAvatarTap;
  final ValueChanged<bool> onWorkingStatusChanged;

  const DriverProfileOverviewSection({
    super.key,
    required this.displayName,
    required this.rating,
    required this.totalTrips,
    required this.displayVehicle,
    required this.displayPlateNumber,
    required this.displayColor,
    required this.displayWorkingArea,
    required this.isOnline,
    required this.profileImageUrl,
    required this.onAvatarTap,
    required this.onWorkingStatusChanged,
  });

  static const primary = Color(0xFF2563EB);
  static const secondary = Color(0xFF4F46E5);
  static const dark = Color(0xFF334155);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GestureDetector(
          onTap: onAvatarTap,
          child: Stack(
            children: [
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [primary, secondary],
                  ),
                ),
                padding: const EdgeInsets.all(3),
                child: CircleAvatar(
                  radius: 56,
                  backgroundColor: Colors.white,
                  backgroundImage: profileImageUrl.isNotEmpty
                      ? NetworkImage(profileImageUrl)
                      : null,
                  child: profileImageUrl.isEmpty
                      ? const Icon(
                          Icons.person,
                          size: 52,
                          color: primary,
                        )
                      : null,
                ),
              ),
              Positioned(
                right: 2,
                bottom: 2,
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: primary,
                    borderRadius: BorderRadius.circular(17),
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: const Icon(
                    Icons.camera_alt,
                    size: 18,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        const Text(
          'Tap to change photo',
          style: TextStyle(
            fontSize: 13,
            color: Colors.black54,
          ),
        ),

        const SizedBox(height: 18),

        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(
                blurRadius: 10,
                color: Color(0x12000000),
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              Text(
                displayName,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: dark,
                ),
              ),
              const SizedBox(height: 8),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.star, size: 18, color: Colors.amber),
                  const SizedBox(width: 4),
                  Text(
                    rating > 0
                        ? rating.toStringAsFixed(1)
                        : '5.00',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Container(
                    width: 1,
                    height: 14,
                    color: Colors.grey.shade300,
                  ),
                  const SizedBox(width: 14),
                  Text(
                    '$totalTrips trips',
                    style: const TextStyle(
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 18),

        SectionCard(
          title: 'Vehicle Information',
          child: Column(
            children: [
              _vehicleRow(Icons.directions_car, displayVehicle),
              const SizedBox(height: 10),
              _vehicleRow(Icons.confirmation_number, displayPlateNumber),
              const SizedBox(height: 10),
              _vehicleRow(Icons.color_lens, displayColor),
            ],
          ),
        ),

        const SizedBox(height: 16),

        SectionCard(
          title: 'Working Preferences',
          child: Column(
            children: [
              InfoRow(
                title: 'Working Area',
                value: displayWorkingArea,
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Working Status',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: dark,
                    ),
                  ),
                  Row(
                    children: [
                      Text(
                        isOnline ? 'Online' : 'Offline',
                        style: TextStyle(
                          fontSize: 13,
                          color: isOnline ? Colors.green : Colors.grey,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Switch(
                        value: isOnline,
                        activeColor: primary,
                        onChanged: onWorkingStatusChanged,
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _vehicleRow(IconData icon, String value) {
    return Row(
      children: [
        Icon(icon, size: 18, color: primary),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              color: dark,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}