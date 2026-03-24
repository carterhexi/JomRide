// lib/Customer/found_driver.dart
import 'package:flutter/material.dart';
import 'package:mae_assignment/Customer/wait_driver.dart';
import 'package:mae_assignment/Customer/user_store.dart';
import 'package:mae_assignment/Booking/driver_info_provider.dart';
import 'package:mae_assignment/Customer/customer_main_page.dart';

class FoundDriverPage extends StatelessWidget {
  const FoundDriverPage({
    super.key,
    required this.pickup,
    required this.destination,
    required this.bookingData,

    this.driverData,

    this.driverName,
    this.carModel,
    this.rating,
    this.traits,
    this.priceText = 'RM15',
    this.driverImageAsset = 'assets/images/DriverPicture.png',
  });

  final String pickup;
  final String destination;

  /// ✅ shared booking payload (contains isCancelled)
  final Map<String, dynamic> bookingData;

  final Map<String, dynamic>? driverData;

  final String? driverName;
  final String? carModel;
  final double? rating;
  final List<String>? traits;

  final String priceText;
  final String driverImageAsset;

  static const double _stroke = 3.0;
  static const _ink = Colors.black;

  @override
  Widget build(BuildContext context) {
    // Ensure cancel flag exists
    bookingData['isCancelled'] ??= false;

    // -------- Resolve driver info --------
    String resolvedName;
    String resolvedCar;
    double resolvedRating;
    List<String> resolvedTraits;

    if (driverData != null) {
      final normalized = DriverInfoProvider.buildDriverInfo(driverData!);
      resolvedName = (normalized['driverName'] as String?) ?? 'Unknown';
      resolvedCar = (normalized['carModel'] as String?) ?? 'Unknown';
      resolvedRating = (normalized['rating'] as num?)?.toDouble() ?? 0.0;

      final trait = (normalized['trait'] as String?) ?? '';
      resolvedTraits = (traits != null && traits!.isNotEmpty)
          ? traits!
          : (trait.isNotEmpty ? [trait] : <String>[]);
    } else {
      resolvedName = driverName ?? 'Unknown';
      resolvedCar = carModel ?? 'Unknown';
      resolvedRating = rating ?? 0.0;
      resolvedTraits = traits ?? const <String>[];
    }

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

    void _onCancel() {
      bookingData['isCancelled'] = true;

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const CustomerMainPage()),
        (route) => false,
      );
    }

    // ✅ Continue booking flow
    void _onConfirm() {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => WaitDriverPage(
            pickup: pickup,
            destination: destination,
            bookingData: bookingData, // ✅ propagate cancel state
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

              const _TopDivider(),

              const Text(
                'Found a Driver!',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: _ink,
                ),
              ),

              const SizedBox(height: 16),

              Expanded(
                child: LayoutBuilder(
                  builder: (context, c) {
                    final isNarrow = c.maxWidth < 560;

                    final infoPanel = _DriverInfoPanel(
                      driverName: resolvedName,
                      carModel: resolvedCar,
                      traits: resolvedTraits,
                      rating: resolvedRating,
                      priceText: priceText,
                      buildStars: buildStars,
                    );

                    if (isNarrow) {
                      return SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            SizedBox(
                              height: 240,
                              child: Image.asset(
                                driverImageAsset,
                                fit: BoxFit.contain,
                              ),
                            ),
                            const SizedBox(height: 14),
                            infoPanel,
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
                      );
                    }

                    return Row(
                      children: [
                        Expanded(
                          child: Image.asset(
                            driverImageAsset,
                            height: 260,
                            fit: BoxFit.contain,
                          ),
                        ),
                        const SizedBox(width: 18),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              infoPanel,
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

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _OutlinedPillButton(label: 'Cancel', onTap: _onCancel),
                  _OutlinedPillButton(label: 'Confirm', onTap: _onConfirm),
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

/* ---------- UI helpers unchanged ---------- */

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
        Text(
          driverName,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),

        if (traits.isNotEmpty) ...[
          ...traits.map(
            (t) => Text('• $t', style: const TextStyle(fontSize: 18)),
          ),
          const SizedBox(height: 12),
        ],

        Text('Car Model: $carModel', style: const TextStyle(fontSize: 18)),
        const SizedBox(height: 8),

        Row(
          children: [
            const Text('Ratings: ', style: TextStyle(fontSize: 18)),
            buildStars(rating),
          ],
        ),
        const SizedBox(height: 8),

        Text('Price: $priceText', style: const TextStyle(fontSize: 18)),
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
    return Material(
      shape: const StadiumBorder(
        side: BorderSide(width: _stroke, color: Colors.black),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
          child: Text(
            label,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }
}
