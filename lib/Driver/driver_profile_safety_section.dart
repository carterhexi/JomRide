import 'package:flutter/material.dart';

class DriverProfileSafetySection extends StatelessWidget {
  const DriverProfileSafetySection({super.key});

  static const primary = Color(0xFF2563EB);
  static const dark = Color(0xFF334155);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _item(
          icon: Icons.local_phone,
          title: 'Emergency Hotline',
          subtitle: '999',
          onTap: () => _dialog(
            context,
            'Emergency Hotline',
            'Call 999 for immediate emergency assistance.',
          ),
        ),
        _item(
          icon: Icons.support_agent,
          title: 'Customer Support',
          subtitle: 'Contact JomRide support team',
          onTap: () => _dialog(
            context,
            'Customer Support',
            'Demo only: No real support available.',
          ),
        ),
        _item(
          icon: Icons.warning_amber_rounded,
          title: 'SOS Guide',
          subtitle: 'What to do in emergencies',
          onTap: () => _dialog(
            context,
            'SOS Guide',
            '1. Stop safely\n2. Call emergency\n3. Report in app',
          ),
        ),
        _item(
          icon: Icons.lock_outline,
          title: 'Account Security',
          subtitle: 'Protect your account',
          onTap: () => _dialog(
            context,
            'Security Tips',
            'Do not share password.\nLogout from shared devices.',
          ),
        ),
      ],
    );
  }

  Widget _item({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            blurRadius: 8,
            color: Color(0x12000000),
          )
        ],
      ),
      child: ListTile(
        onTap: onTap,
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: primary.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: primary),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(subtitle),
      ),
    );
  }

  void _dialog(BuildContext context, String title, String content) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}