import 'package:flutter/material.dart';

class DriverTripRouteSection extends StatelessWidget {
  final String pickup;
  final String dropoff;
  final String fare;

  const DriverTripRouteSection({
    super.key,
    required this.pickup,
    required this.dropoff,
    required this.fare,
  });

  /// 🎨 Theme
  static const primary = Color(0xFF2563EB);
  static const secondary = Color(0xFF4F46E5);
  static const dark = Color(0xFF334155);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        /// 🚗 ROUTE CARD
        Container(
          width: double.infinity,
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Current Trip',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: dark,
                ),
              ),
              const SizedBox(height: 16),

              /// 🔥 ROUTE VISUAL
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// LINE + DOT
                  Column(
                    children: [
                      _dot(primary),
                      Container(
                        width: 2,
                        height: 40,
                        color: Colors.grey.shade300,
                      ),
                      _dot(secondary),
                    ],
                  ),

                  const SizedBox(width: 12),

                  /// TEXT
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _locationText('Pickup Point', pickup),
                        const SizedBox(height: 18),
                        _locationText('Drop-off Point', dropoff),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        /// 💰 FARE CARD（重点）
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [primary, secondary],
            ),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            children: [
              const Text(
                'Trip Fare',
                style: TextStyle(
                  color: Colors.white70,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                fare,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// 🔹 Dot
  Widget _dot(Color color) {
    return Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }

  /// 🔹 Location text
  Widget _locationText(String title, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.black54,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: dark,
          ),
        ),
      ],
    );
  }
}