import 'package:flutter/material.dart';
import 'driver_profile_widgets.dart';

class DriverProfileSafetySection extends StatelessWidget {
  const DriverProfileSafetySection({super.key});

  void _dialog(BuildContext context, String title, String content) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Close',
              style: TextStyle(color: Color(0xFF2563EB)),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SafetyActionItem(
          title: 'Emergency Hotline',
          subtitle: '999',
          icon: Icons.local_phone,
          onTap: () => _dialog(context, 'Emergency Hotline', 'Call 999'),
        ),
        const SizedBox(height: 12),
        SafetyActionItem(
          title: 'Customer Support',
          subtitle: 'Contact JomRide support team',
          icon: Icons.support_agent,
          onTap: () => _dialog(context, 'Support', 'Demo only'),
        ),
        const SizedBox(height: 12),
        SafetyActionItem(
          title: 'SOS Guide',
          subtitle: 'Safety guidance',
          icon: Icons.warning_amber_rounded,
          onTap: () => _dialog(context, 'SOS Guide', 'Follow safety steps'),
        ),
        const SizedBox(height: 12),
        SafetyActionItem(
          title: 'Account Security',
          subtitle: 'Security tips',
          icon: Icons.lock_outline,
          onTap: () => _dialog(context, 'Security', 'Keep account safe'),
        ),
      ],
    );
  }
}