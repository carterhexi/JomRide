// lib/Customer/customer_edit_profile.dart
import 'package:flutter/material.dart';

class CustomerEditProfilePage extends StatefulWidget {
  const CustomerEditProfilePage({
    super.key,
    required this.name,
    required this.email,
    required this.passwordMasked, // initial masked string like "*******"
    this.profileImageAsset = 'assets/images/CustomerProfilePic.png',
    this.balanceText = 'RM1,000', required String phone, required String customerId,
  });

  final String name;
  final String email;
  final String passwordMasked;
  final String profileImageAsset;
  final String balanceText;

  @override
  State<CustomerEditProfilePage> createState() =>
      _CustomerEditProfilePageState();
}

class _CustomerEditProfilePageState extends State<CustomerEditProfilePage> {
  static const double _stroke = 3.0;
  static const _ink = Colors.black;

  late final TextEditingController _nameCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _passwordCtrl;
  late String _imagePath; // simple: hold an asset path string

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.name);
    _emailCtrl = TextEditingController(text: widget.email);
    // For editing, show nothing but let the user type a new password if desired.
    _passwordCtrl = TextEditingController();
    _imagePath = widget.profileImageAsset;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  void _handleBack() {
    Navigator.of(context).maybePop();
  }

  Future<void> _handleChangeImage() async {
    // Keep it simple: toggle between two known assets or let user type a path.
    // You can replace this with image picker later.
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Image picker not implemented. Using current image.'),
      ),
    );
  }

  // lib/Customer/customer_edit_profile.dart (inside _handleSave)
  void _handleSave() {
    final updated = {
      'name': _nameCtrl.text.trim(),
      'email': _emailCtrl.text.trim(),
      'newPassword': _passwordCtrl.text, // raw (optional)
      'profileImageAsset': _imagePath, // if you allow changing photo
    };
    Navigator.of(context).pop<Map<String, dynamic>>(updated);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE9ECEF),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top bar: logo (left) + profile image (right)
              Row(
                children: [
                  const _LogoImage(),
                  const Spacer(),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.asset(
                      _imagePath,
                      height: 64,
                      width: 64,
                      fit: BoxFit.cover,
                    ),
                  ),
                ],
              ),

              // Divider under top bar
              const _TopDivider(),

              const Text(
                'Edit Profile',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: _ink,
                  height: 1.2,
                ),
              ),

              const SizedBox(height: 16),

              // Form fields
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      _OutlinedTextField(
                        label: 'Name',
                        controller: _nameCtrl,
                        keyboardType: TextInputType.name,
                      ),
                      const SizedBox(height: 12),
                      _OutlinedTextField(
                        label: 'E-mail',
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 12),
                      _OutlinedTextField(
                        label: 'New Password (optional)',
                        controller: _passwordCtrl,
                        obscureText: true,
                      ),
                      const SizedBox(height: 12),

                      // Change image action (simple stub)
                      Align(
                        alignment: Alignment.centerRight,
                        child: _OutlinedPillButton(
                          label: 'Change Photo',
                          onTap: _handleChangeImage,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 8),

              // Bottom action row: Back / Save
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _OutlinedPillButton(label: 'Back', onTap: _handleBack),
                  _OutlinedPillButton(label: 'Save', onTap: _handleSave),
                ],
              ),

              const SizedBox(height: 12),

              // Bottom balance bar
              Container(
                decoration: const BoxDecoration(
                  border: Border(
                    top: BorderSide(color: _ink, width: _stroke),
                  ),
                ),
                padding: const EdgeInsets.only(top: 10),
                child: Row(
                  children: [
                    Expanded(
                      child: RichText(
                        text: TextSpan(
                          style: const TextStyle(color: _ink, fontSize: 16),
                          children: [
                            const TextSpan(
                              text: 'Balance: ',
                              style: TextStyle(color: Color(0xFF444444)),
                            ),
                            TextSpan(
                              text: widget.balanceText,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                color: _ink,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Outlined text field in your style
class _OutlinedTextField extends StatelessWidget {
  const _OutlinedTextField({
    required this.label,
    required this.controller,
    this.obscureText = false,
    this.keyboardType,
  });

  final String label;
  final TextEditingController controller;
  final bool obscureText;
  final TextInputType? keyboardType;

  static const double _stroke = 3.0;

  @override
  Widget build(BuildContext context) {
    const _ink = Colors.black;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: _ink,
          ),
        ),
        const SizedBox(height: 6),
        Material(
          color: Colors.white,
          shape: RoundedRectangleBorder(
            side: const BorderSide(width: _stroke, color: _ink),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: TextField(
              controller: controller,
              obscureText: obscureText,
              keyboardType: keyboardType,
              decoration: const InputDecoration(
                isDense: true,
                border: InputBorder.none,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Divider under top bar
class _TopDivider extends StatelessWidget {
  const _TopDivider();

  static const double _stroke = 3.0;
  static const _ink = Colors.black;

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(top: 8, bottom: 12),
      child: Divider(height: 0, thickness: _stroke, color: _ink),
    );
  }
}

/// Top-left logo image (plain)
class _LogoImage extends StatelessWidget {
  const _LogoImage();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 53,
      child: Image.asset('assets/images/JomRideLogo.png', fit: BoxFit.contain),
    );
  }
}

/// Outlined pill button (Back / Save / Change Photo)
class _OutlinedPillButton extends StatelessWidget {
  const _OutlinedPillButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  static const double _stroke = 3.0;

  @override
  Widget build(BuildContext context) {
    const _ink = Colors.black;
    return Material(
      color: Colors.white,
      shape: const StadiumBorder(
        side: BorderSide(width: _stroke, color: _ink),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
          child: Text(
            label,
            style: const TextStyle(
              color: _ink,
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
          ),
        ),
      ),
    );
  }
}
