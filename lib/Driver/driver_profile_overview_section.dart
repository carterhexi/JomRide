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
    required this.onWorkingStatusChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const CircleAvatar(
          radius: 42,
          child: Icon(Icons.person, size: 42),
        ),
        const SizedBox(height: 12),
        Text(
          displayName,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          rating > 0
              ? 'Rating: ${rating.toStringAsFixed(1)} ★'
              : 'No rating yet',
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
              Text('Vehicle: $displayVehicle'),
              const SizedBox(height: 8),
              Text('Plate Number: $displayPlateNumber'),
              const SizedBox(height: 8),
              Text('Color: $displayColor'),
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
                    ),
                  ),
                  Switch(
                    value: isOnline,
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