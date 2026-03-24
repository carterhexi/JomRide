import 'package:flutter/material.dart';
import 'package:mae_assignment/Customer/customer_edit_profile.dart';
import 'package:mae_assignment/Customer/user_store.dart';
import 'package:mae_assignment/Customer/rides_store.dart';
import 'package:mae_assignment/Customer/vouchers_store.dart';
import 'package:mae_assignment/main.dart';

class CustomerProfilePage extends StatefulWidget {
  const CustomerProfilePage({super.key});

  @override
  State<CustomerProfilePage> createState() => _CustomerProfilePageState();
}

class _CustomerProfilePageState extends State<CustomerProfilePage> {
  static const double _stroke = 3.0;
  static const _ink = Colors.black;

  Future<void> _openEdit() async {
    final data = UserStore.user.value;

    final updated =
        await Navigator.of(context).push<Map<String, dynamic>>(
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

    if (updated == null) return;

    UserStore.user.value = data.copyWith(
      name: (updated['name'] as String?)?.trim().isNotEmpty == true
          ? updated['name']
          : data.name,
      email: (updated['email'] as String?)?.trim().isNotEmpty == true
          ? updated['email']
          : data.email,
      passwordMasked:
          (updated['newPassword'] as String?)?.isNotEmpty == true
              ? '*******'
              : data.passwordMasked,
      profileImageAsset:
          (updated['profileImageAsset'] as String?)?.isNotEmpty == true
              ? updated['profileImageAsset']
              : data.profileImageAsset,
    );
  }

  void _handleLogout() {
    RidesStore.rides.value = <RideEntry>[];
    VouchersStore.vouchers.value = <Voucher>[];

    UserStore.user.value = UserStore.user.value.copyWith(
      name: 'Wong Zhi Xian',
      email: 'wong@gmail.com',
      passwordMasked: '*******',
      balanceText: 'RM1,000',
      profileImageAsset: 'assets/images/CustomerProfilePic.png',
      customerId: 'CUST-0001',
      phone: '+60 12-345 6789',
    );

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const MyApp()),
      (route) => false,
    );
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
              Row(
                children: [
                  const _LogoImage(),
                  const Spacer(),
                  ValueListenableBuilder<UserData>(
                    valueListenable: UserStore.user,
                    builder: (_, data, __) => ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.asset(
                        data.profileImageAsset,
                        height: 64,
                        width: 64,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ],
              ),

              const _TopDivider(),

              const Text(
                'Profile',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: _ink,
                ),
              ),

              const SizedBox(height: 16),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(right: 6),
                  child: ValueListenableBuilder<UserData>(
                    valueListenable: UserStore.user,
                    builder: (_, data, __) => Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _ProfileLine(label: 'Name', value: data.name),
                        const SizedBox(height: 12),
                        _ProfileLine(
                            label: 'Customer ID', value: data.customerId),
                        const SizedBox(height: 12),
                        _ProfileLine(label: 'Phone', value: data.phone),
                        const SizedBox(height: 12),
                        _ProfileLine(label: 'E-mail', value: data.email),
                        const SizedBox(height: 12),
                        _ProfileLine(
                          label: 'Password',
                          value: data.passwordMasked,
                        ),
                      ],
                    ),
                  ),
                ),
              ),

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
                  _OutlinedPillButton(
                    label: 'Log out',
                    onTap: _handleLogout,
                  ),
                ],
              ),

              const SizedBox(height: 12),

              Container(
                decoration: const BoxDecoration(
                  border: Border(
                    top: BorderSide(color: _ink, width: _stroke),
                  ),
                ),
                padding: const EdgeInsets.only(top: 10),
                child: ValueListenableBuilder<UserData>(
                  valueListenable: UserStore.user,
                  builder: (_, data, __) => RichText(
                    text: TextSpan(
                      style: const TextStyle(color: _ink, fontSize: 16),
                      children: [
                        const TextSpan(
                          text: 'Balance: ',
                          style: TextStyle(color: Color(0xFF444444)),
                        ),
                        TextSpan(
                          text: data.balanceText,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopDivider extends StatelessWidget {
  const _TopDivider();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(top: 8, bottom: 12),
      child: Divider(thickness: 3, color: Colors.black),
    );
  }
}

class _LogoImage extends StatelessWidget {
  const _LogoImage();

  @override
  Widget build(BuildContext context) {
    return Image.asset('assets/images/JomRideLogo.png', height: 53);
  }
}

class _ProfileLine extends StatelessWidget {
  const _ProfileLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        style:
            const TextStyle(fontSize: 18, color: Colors.black, height: 1.4),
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

class _OutlinedPillButton extends StatelessWidget {
  const _OutlinedPillButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const StadiumBorder(
        side: BorderSide(width: 3, color: Colors.black),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
          child: Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
          ),
        ),
      ),
    );
  }
}
