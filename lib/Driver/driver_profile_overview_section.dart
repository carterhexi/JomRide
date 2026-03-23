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

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GestureDetector(
          onTap: onAvatarTap,
          child: Stack(
            children: [
              CircleAvatar(
                radius: 56,
                backgroundColor: const Color(0xFFDBEAFE),
                backgroundImage:
                    profileImageUrl.isNotEmpty ? NetworkImage(profileImageUrl) : null,
                child: profileImageUrl.isEmpty
                    ? const Icon(
                        Icons.person,
                        size: 52,
                        color: Color(0xFF2563EB),
                      )
                    : null,
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: const Color(0xFF2563EB),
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
          'Tap to upload photo',
          style: TextStyle(
            fontSize: 13,
            color: Colors.black54,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          displayName,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Color(0xFF334155),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          rating > 0 ? 'Rating: ${rating.toStringAsFixed(1)} ★' : '5.00 ★',
          style: const TextStyle(
            fontSize: 15,
            color: Colors.black54,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Total Rides: $totalTrips',
          style: const TextStyle(
            fontSize: 15,
            color: Colors.black54,
          ),
        ),
        const SizedBox(height: 24),
        SectionCard(
          title: 'Vehicle Information',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Vehicle: $displayVehicle',
                style: const TextStyle(color: Color(0xFF334155)),
              ),
              const SizedBox(height: 8),
              Text(
                'Plate Number: $displayPlateNumber',
                style: const TextStyle(color: Color(0xFF334155)),
              ),
              const SizedBox(height: 8),
              Text(
                'Color: $displayColor',
                style: const TextStyle(color: Color(0xFF334155)),
              ),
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
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Working Status',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF334155),
                    ),
                  ),
                  Switch(
                    value: isOnline,
                    activeColor: const Color(0xFF2563EB),
                    onChanged: onWorkingStatusChanged,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}