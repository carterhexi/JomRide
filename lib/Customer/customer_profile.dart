// lib/Customer/customer_profile.dart
import 'package:flutter/material.dart';
import 'package:mae_assignment/Customer/customer_edit_profile.dart';
import 'package:mae_assignment/Customer/user_store.dart'; // uses your existing store path

class CustomerProfilePage extends StatefulWidget {
  const CustomerProfilePage({super.key});

  @override
  State<CustomerProfilePage> createState() => _CustomerProfilePageState();
}

class _CustomerProfilePageState extends State<CustomerProfilePage> {
  static const double _stroke = 3.0;
  static const _ink = Colors.black;

  Future<void> _openEdit() async {
    // Read current values from the global store
    final data = UserStore.user.value;

    // Open edit page with current values
    final updated = await Navigator.of(context).push<Map<String, dynamic>>(
      MaterialPageRoute(
        builder: (_) => CustomerEditProfilePage(
          name: data.name,
          email: data.email,
          passwordMasked: data.passwordMasked,
          balanceText: data.balanceText,
          profileImageAsset: data.profileImageAsset,
        ),
      ),
    );

    // If user saved changes, write them back to the global store so all pages update
    if (updated != null) {
      final next = data.copyWith(
        name: (updated['name'] as String?)?.trim().isNotEmpty == true
            ? updated['name'] as String
            : data.name,
        email: (updated['email'] as String?)?.trim().isNotEmpty == true
            ? updated['email'] as String
            : data.email,
        // If a new password string was provided, keep display masked in the store
        passwordMasked: (updated['newPassword'] as String?)?.isNotEmpty == true
            ? '*******'
            : data.passwordMasked,
        profileImageAsset:
            (updated['profileImageAsset'] as String?)?.isNotEmpty == true
                ? updated['profileImageAsset'] as String
                : data.profileImageAsset,
      );

      UserStore.user.value = next;
      UserStore.user.notifyListeners(); // notify all listeners (main page, etc.)
    }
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
                  ValueListenableBuilder<UserData>(
                    valueListenable: UserStore.user,
                    builder: (_, data, __) {
                      return ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.asset(
                          data.profileImageAsset,
                          height: 64,
                          width: 64,
                          fit: BoxFit.cover,
                        ),
                      );
                    },
                  ),
                ],
              ),

              // Divider under the top bar
              const _TopDivider(),

              // Title
              const Text(
                'Profile',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: _ink,
                  height: 1.15,
                ),
              ),

              const SizedBox(height: 16),

              // Details block (reactive to global store)
              Expanded(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ValueListenableBuilder<UserData>(
                      valueListenable: UserStore.user,
                      builder: (_, data, __) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _ProfileLine(label: 'Name', value: data.name),
                            const SizedBox(height: 12),
                            _ProfileLine(label: 'E-mail', value: data.email),
                            const SizedBox(height: 12),
                            _ProfileLine(
                              label: 'Password',
                              value: data.passwordMasked,
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 8),

              // Bottom action row: Back / Edit (outlined)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _OutlinedPillButton(
                    label: 'Back',
                    onTap: () => Navigator.of(context).maybePop(),
                  ),
                  _OutlinedPillButton(
                    label: 'Edit',
                    onTap: _openEdit,
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Bottom balance bar (reactive to global store)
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
                      child: ValueListenableBuilder<UserData>(
                        valueListenable: UserStore.user,
                        builder: (_, data, __) {
                          return RichText(
                            text: TextSpan(
                              style:
                                  const TextStyle(color: _ink, fontSize: 16),
                              children: [
                                const TextSpan(
                                  text: 'Balance: ',
                                  style:
                                      TextStyle(color: Color(0xFF444444)),
                                ),
                                TextSpan(
                                  text: data.balanceText,
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w900,
                                    color: _ink,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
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

/// Top-left logo image (plain, no border)
class _LogoImage extends StatelessWidget {
  const _LogoImage();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 53,
      child: Image.asset(
        'assets/images/JomRideLogo.png',
        fit: BoxFit.contain,
      ),
    );
  }
}

/// One profile line like "Name: Wong Zhi Xian"
class _ProfileLine extends StatelessWidget {
  const _ProfileLine({required this.label, required this.value});

  final String label;
  final String value;

  static const _ink = Colors.black;

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        style: const TextStyle(fontSize: 18, color: _ink, height: 1.4),
        children: [
          TextSpan(
            text: '$label: ',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          TextSpan(text: value),
        ],
      ),
    );
  }
}

/// Outlined pill button (Back / Edit)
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