// lib/Customer/found_driver.dart
import 'package:flutter/material.dart';
import 'package:mae_assignment/Customer/wait_driver.dart';
import 'package:mae_assignment/Customer/user_store.dart';

class FoundDriverPage extends StatelessWidget {
  const FoundDriverPage({
    super.key,
    required this.driverName,
    required this.carModel,
    required this.rating,            // 0.0–5.0
    required this.priceText,         // e.g., "RM15"
    required this.traits,            // e.g., ["Friendly", "Talkative"]
    required this.driverImageAsset,  // e.g., 'assets/images/DriverPicture.png'
    required this.pickup,            // carried from FindRidesPage
    required this.destination,       // carried from FindRidesPage
    this.onCancel,
    this.onConfirm,
  });

  final String pickup;
  final String destination;

  final String driverName;
  final String carModel;
  final double rating;
  final String priceText;
  final List<String> traits;
  final String driverImageAsset;

  final VoidCallback? onCancel;
  final VoidCallback? onConfirm;

  static const double _stroke = 3.0;
  static const _ink = Colors.black;

  @override
  Widget build(BuildContext context) {
    Widget buildStars(double value) {
      final full = value.floor();
      final half = (value - full) >= 0.5;
      const total = 5;
      final icons = <Widget>[];
      for (int i = 0; i < full; i++) {
        icons.add(const Icon(Icons.star, color: Colors.amber, size: 22));
      }
      if (half && full < total) {
        icons.add(const Icon(Icons.star_half, color: Colors.amber, size: 22));
      }
      while (icons.length < total) {
        icons.add(const Icon(Icons.star_border, color: Colors.amber, size: 22));
      }
      return Row(children: icons);
    }

    void _goToWaitDriver() {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => WaitDriverPage(
            pickup: pickup,
            destination: destination,
            // (eta/distance optional; page generates random values if not provided)
          ),
        ),
      );
    }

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
                  Image.asset(
                    'assets/images/JomRideLogo.png',
                    height: 53,
                    fit: BoxFit.contain,
                  ),
                  const Spacer(),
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

              // Divider under the top bar
              const _TopDivider(),

              const Text(
                'Found a Driver!',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: _ink,
                  height: 1.2,
                ),
              ),

              const SizedBox(height: 16),

              // Driver section
              Expanded(
                child: LayoutBuilder(
                  builder: (context, c) {
                    final isNarrow = c.maxWidth < 560;

                    if (isNarrow) {
                      // Vertical layout on narrow screens
                      return SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Plain driver image (fit whole image, no crop)
                            SizedBox(
                              height: 240,
                              child: Image.asset(
                                driverImageAsset,
                                fit: BoxFit.contain,
                                alignment: Alignment.center,
                              ),
                            ),
                            const SizedBox(height: 14),
                            _DriverInfoPanel(
                              driverName: driverName,
                              carModel: carModel,
                              traits: traits,
                              rating: rating,
                              priceText: priceText,
                              buildStars: buildStars,
                            ),
                            const SizedBox(height: 12),
                            // Show route context
                            Text(
                              'From: $pickup\nTo: $destination',
                              style: const TextStyle(
                                fontSize: 14,
                                color: Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    // Side-by-side on wider screens
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Plain driver image (fit whole image, no crop)
                        Expanded(
                          flex: 6,
                          child: SizedBox(
                            height: 260,
                            child: Center(
                              child: Image.asset(
                                driverImageAsset,
                                fit: BoxFit.contain,
                                alignment: Alignment.center,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 18),
                        Expanded(
                          flex: 7,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _DriverInfoPanel(
                                driverName: driverName,
                                carModel: carModel,
                                traits: traits,
                                rating: rating,
                                priceText: priceText,
                                buildStars: buildStars,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'From: $pickup\nTo: $destination',
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Colors.black54,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),

              const SizedBox(height: 12),

              // Bottom action row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _OutlinedPillButton(
                    label: 'Cancel',
                    onTap: onCancel ?? () => Navigator.of(context).maybePop(),
                  ),
                  _OutlinedPillButton(
                    label: 'Confirm',
                    onTap: onConfirm ?? _goToWaitDriver,
                  ),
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

class _DriverInfoPanel extends StatelessWidget {
  const _DriverInfoPanel({
    required this.driverName,
    required this.carModel,
    required this.traits,
    required this.rating,
    required this.priceText,
    required this.buildStars,
  });

  final String driverName;
  final String carModel;
  final List<String> traits;
  final double rating;
  final String priceText;
  final Widget Function(double) buildStars;

  static const _ink = Colors.black;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Name
        Text(
          driverName,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: _ink,
          ),
        ),
        const SizedBox(height: 8),

        // Traits
        if (traits.isNotEmpty) ...[
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: traits
                .map(
                  (t) => Row(
                    children: [
                      const Text(
                        '• ',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          t,
                          style: const TextStyle(fontSize: 18, color: _ink),
                        ),
                      ),
                    ],
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 12),
        ],

        // Car model
        RichText(
          text: TextSpan(
            style: const TextStyle(fontSize: 18, color: _ink),
            children: [
              const TextSpan(
                text: 'Car Model: ',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              TextSpan(text: carModel),
            ],
          ),
        ),
        const SizedBox(height: 8),

        // Ratings
        Row(
          children: [
            const Text(
              'Ratings: ',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            buildStars(rating),
          ],
        ),
        const SizedBox(height: 8),

        // Price
        RichText(
          text: TextSpan(
            style: const TextStyle(fontSize: 18, color: _ink),
            children: [
              const TextSpan(
                text: 'Price: ',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              TextSpan(text: priceText),
            ],
          ),
        ),
      ],
    );
  }
}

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