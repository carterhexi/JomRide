import 'package:flutter/material.dart';
import 'driver_profile_widgets.dart';

class DriverProfileSafetySection extends StatelessWidget {
  const DriverProfileSafetySection({super.key});

  void _showEmergencyHotlineDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Emergency Hotline'),
        content: const Text(
          'For urgent emergencies, please contact:\n\n'
          '999\n\n'
          'Use this hotline for immediate emergency assistance.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showCustomerSupportDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Customer Support'),
        content: const Text(
          'JomRide Support\n\n'
          'Hotline: +60 3-1234 5678\n'
          'Email: support@jomride.com\n'
          'Hours: 8:00 AM - 10:00 PM',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showSosGuideDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('SOS Guide'),
        content: const Text(
          'If you are in danger during a trip:\n\n'
          '1. Stop at a safe location.\n'
          '2. Contact emergency services immediately.\n'
          '3. Use the in-trip SOS button.\n'
          '4. Inform JomRide support as soon as possible.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showAccountSecurityDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Account Security'),
        content: const Text(
          'Security Tips:\n\n'
          '- Keep your password private.\n'
          '- Do not share your login with others.\n'
          '- Log out from shared devices.\n'
          '- Change your password regularly.\n'
          '- More advanced security features coming soon.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SafetyActionItem(
          title: 'Emergency Hotline',
          subtitle: '999',
          icon: Icons.local_phone,
          onTap: () => _showEmergencyHotlineDialog(context),
        ),
        const SizedBox(height: 12),
        SafetyActionItem(
          title: 'Customer Support',
          subtitle: 'Contact JomRide support team',
          icon: Icons.support_agent,
          onTap: () => _showCustomerSupportDialog(context),
        ),
        const SizedBox(height: 12),
        SafetyActionItem(
          title: 'SOS Guide',
          subtitle: 'Safety guidance during active trip emergencies',
          icon: Icons.warning_amber_rounded,
          onTap: () => _showSosGuideDialog(context),
        ),
        const SizedBox(height: 12),
        SafetyActionItem(
          title: 'Account Security',
          subtitle: 'Password and account protection tips',
          icon: Icons.lock_outline,
          onTap: () => _showAccountSecurityDialog(context),
        ),
      ],
    );
  }
}