// lib/Customer/find_rides.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:mae_assignment/Customer/found_driver.dart';
import 'package:mae_assignment/Customer/user_store.dart';

class FindRidesPage extends StatefulWidget {
  const FindRidesPage({
    super.key,
    required this.pickup,
    required this.destination,
  });

  final String pickup;
  final String destination;

  @override
  State<FindRidesPage> createState() => _FindRidesPageState();
}

class _FindRidesPageState extends State<FindRidesPage> {
  static const double _stroke = 3.0;
  static const _ink = Colors.black;

  // Simple animated dots for "Finding Drivers..."
  late Timer _timer;
  int _dotCount = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 500), (_) {
      if (!mounted) return;
      setState(() => _dotCount = (_dotCount + 1) % 4);
    });

    // TODO: Trigger ride request / start listening for assignment here.
    // e.g., start a Firestore listener for /rides/{rideId}.status
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  String get _findingText => 'Finding Drivers${'.' * _dotCount}';

  void _onCancel() {
    // TODO: optionally cancel the ride request in Firestore before popping.
    Navigator.of(context).maybePop();
  }

  void _onConfirm() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => FoundDriverPage(
          driverName: 'Ali Mohammad',
          carModel: 'Proton Axia',
          rating: 5.0,
          priceText: 'RM15',
          traits: const ['Friendly', 'Talkative'],
          driverImageAsset: 'assets/images/DriverPicture.png',
          // pass along the route context so later pages can log to history
          pickup: widget.pickup,
          destination: widget.destination,
        ),
      ),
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
              // Top bar: logo (left) + profile image (right)
              Row(
                children: [
                  const _LogoImage(), // plain logo
                  const Spacer(),
                  // Profile image (exception: rounded allowed)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.asset(
                      'assets/images/CustomerProfilePic.png',
                      height: 48,
                      width: 48,
                      fit: BoxFit.cover,
                    ),
                  ),
                ],
              ),

              // ===== Divider under the top bar =====
              const _TopDivider(),

              // Title: Finding Drivers...
              Text(
                _findingText,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: _ink,
                  height: 1.2,
                ),
              ),

              // Show pickup/destination context
              Text(
                'From: ${widget.pickup}\nTo: ${widget.destination}',
                style: const TextStyle(fontSize: 14, color: Colors.black54),
              ),
              const SizedBox(height: 12),

              // Map / image placeholder area (plain image, no border, no rounding)
              Expanded(
                child: Center(
                  child: Image.asset(
                    'assets/images/MapPicture.png',
                    width: 300,
                    height: 290,
                    fit: BoxFit.cover, // change to BoxFit.contain for no cropping
                  ),
                ),
              ),

              const SizedBox(height: 8),

              // Bottom action row: Cancel / Confirm
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _OutlinedPillButton(label: 'Cancel', onTap: _onCancel),
                  _OutlinedPillButton(label: 'Confirm', onTap: _onConfirm),
                ],
              ),

              const SizedBox(height: 12),

              // Bottom balance bar (reactive to UserStore)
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
                                style: TextStyle(color: Color(0xFF444444)),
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

/// Divider under top bar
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

/// Top-left logo image (no border)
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

/// Outlined pill button (for Cancel / Confirm)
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
