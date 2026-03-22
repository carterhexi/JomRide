// lib/Customer/customer_main_page.dart
import 'package:flutter/material.dart';
import 'package:mae_assignment/Customer/book_rides.dart';

class CustomerMainPage extends StatelessWidget {
  const CustomerMainPage({super.key});

  // Replace these later with Firebase values
  final String userName = "Wong";
  final String balanceText = "RM1,000";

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
              // Top bar: logo + profile picture (exception: profile can be rounded)
              Row(
                children: [
                  const _LogoBadge(),
                  const Spacer(),
                  SizedBox(
                    height: 48,
                    width: 48,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.asset(
                        'assets/images/CustomerProfilePic.png',
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ],
              ),

              // ===== Divider under the top bar =====
              const _TopDivider(),

              // Greeting
              Text(
                "Welcome, $userName!",
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: _ink,
                  height: 1.2,
                ),
              ),

              const SizedBox(height: 12),

              // 2×2 grid of action tiles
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
                    label: "Book\nRides",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const BookRidesPage(),
                        ),
                      );
                    },
                  ),
                  ActionTile(
                    icon: Icons.person,
                    label: "Profile",
                    onTap: () {
                      // TODO: Navigator.push to Profile page
                    },
                  ),
                  ActionTile(
                    icon: Icons.history,
                    label: "History",
                    onTap: () {
                      // TODO: Navigator.push to History page
                    },
                  ),
                  ActionTile(
                    icon: Icons.local_offer_outlined,
                    label: "Discounts",
                    onTap: () {
                      // TODO: Navigator.push to Discounts page
                    },
                  ),
                ],
              ),

              const Spacer(),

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
                              text: "Balance: ",
                              style: TextStyle(color: Color(0xFF444444)),
                            ),
                            TextSpan(
                              text: balanceText,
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
                    // Circular "+" button
                    InkWell(
                      onTap: () {
                        // TODO: Top up / add funds action
                      },
                      borderRadius: BorderRadius.circular(28),
                      child: Container(
                        height: 54,
                        width: 54,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(color: _ink, width: _stroke),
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

/// Thin horizontal divider under the top bar
class _TopDivider extends StatelessWidget {
  const _TopDivider();

  static const double _stroke = 3.0;
  static const _ink = Colors.black;

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(top: 8, bottom: 12),
      child: Divider(
        height: 0,
        thickness: _stroke,
        color: _ink,
      ),
    );
  }
}

/// JomRide logo (plain image, no border)
class _LogoBadge extends StatelessWidget {
  const _LogoBadge();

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

/// Reusable outlined tile
class ActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const ActionTile({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  static const double _stroke = 3.0;
  static const _ink = Colors.black;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        side: const BorderSide(width: _stroke, color: _ink),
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
              Icon(icon, size: 56, color: _ink),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  height: 1.15,
                  color: _ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}