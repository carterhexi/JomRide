import 'package:flutter/material.dart';

class DriverTripActionsSection extends StatelessWidget {
  final VoidCallback onCustomerSupport;
  final VoidCallback onSos;
  final VoidCallback onCompleteTrip;

  const DriverTripActionsSection({
    super.key,
    required this.onCustomerSupport,
    required this.onSos,
    required this.onCompleteTrip,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
                onPressed: onCustomerSupport,
                child: const Text('Customer Support'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
                onPressed: onSos,
                child: const Text('SOS'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              minimumSize: const Size.fromHeight(54),
            ),
            onPressed: onCompleteTrip,
            child: const Text('Complete Trip'),
          ),
        ),
      ],
    );
  }
}