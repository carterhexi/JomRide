import 'package:flutter/material.dart';
import 'package:mae_assignment/Customer/book_rides.dart';
import 'package:mae_assignment/Customer/customer_discount.dart';
import 'package:mae_assignment/Customer/customer_profile.dart';
import 'package:mae_assignment/Customer/customer_topup.dart';
import 'package:mae_assignment/Customer/rides_history.dart';
import 'package:mae_assignment/Customer/user_store.dart';

class CustomerMainPage extends StatelessWidget {
  const CustomerMainPage({super.key});

  static const double _stroke = 3.0;
  static const _ink = Colors.black;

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
                  const _LogoBadge(),
                  const Spacer(),
                  ValueListenableBuilder<UserData>(
                    valueListenable: UserStore.user,
                    builder: (_, data, __) => ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.asset(
                        data.profileImageAsset,
                        height: 48,
                        width: 48,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ],
              ),

              const _TopDivider(),

              ValueListenableBuilder<UserData>(
                valueListenable: UserStore.user,
                builder: (_, data, __) => Text(
                  'Welcome, ${data.name}!',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: _ink,
                  ),
                ),
              ),

              const SizedBox(height: 12),

              GridView.count(
                crossAxisCount: 2,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 1.05,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  ActionTile(
                    icon: Icons.directions_car_filled,
                    label: 'Book\nRides',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const BookRidesPage(),
                      ),
                    ),
                  ),
                  ActionTile(
                    icon: Icons.person,
                    label: 'Profile',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const CustomerProfilePage(),
                      ),
                    ),
                  ),
                  ActionTile(
                    icon: Icons.history,
                    label: 'History',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const RidesHistoryPage(),
                      ),
                    ),
                  ),
                  ActionTile(
                    icon: Icons.local_offer_outlined,
                    label: 'Discounts',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const CustomerDiscountsPage(),
                      ),
                    ),
                  ),
                ],
              ),

              const Spacer(),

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
                        builder: (_, data, __) => RichText(
                          text: TextSpan(
                            style: const TextStyle(color: _ink, fontSize: 16),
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
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const CustomerTopUpPage(),
                        ),
                      ),
                      borderRadius: BorderRadius.circular(28),
                      child: Container(
                        height: 54,
                        width: 54,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border:
                              Border.all(color: _ink, width: _stroke),
                        ),
                        child: const Center(
                          child: Icon(Icons.add, size: 26, color: _ink),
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

class _LogoBadge extends StatelessWidget {
  const _LogoBadge();

  @override
  Widget build(BuildContext context) {
    return Image.asset('assets/images/JomRideLogo.png', height: 53);
  }
}

class ActionTile extends StatelessWidget {
  const ActionTile({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        side: const BorderSide(width: 3, color: Colors.black),
        borderRadius: BorderRadius.circular(20),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 56, color: Colors.black),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  height: 1.15,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}