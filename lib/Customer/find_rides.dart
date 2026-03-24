// lib/Customer/find_rides.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:mae_assignment/Customer/found_driver.dart';
import 'package:mae_assignment/Customer/user_store.dart';
import 'package:mae_assignment/Booking/customer_info_provider.dart';
import 'package:mae_assignment/services/route_summary_service.dart';
import 'package:mae_assignment/Customer/customer_main_page.dart';

class FindRidesPage extends StatefulWidget {
  const FindRidesPage({
    super.key,
    required this.pickup,
    required this.destination,
    required this.bookingData,
  });

  final String pickup;
  final String destination;
  final Map<String, dynamic> bookingData;

  @override
  State<FindRidesPage> createState() => _FindRidesPageState();
}

class _FindRidesPageState extends State<FindRidesPage> {
  static const double _stroke = 3.0;
  static const _ink = Colors.black;

  // ✅ cancellation source (shared via bookingData)
  bool isCancelled = false;

  // Animated dots
  late Timer _timer;
  int _dotCount = 0;

  @override
  void initState() {
    super.initState();

    // ensure default value exists
    widget.bookingData['isCancelled'] ??= false;

    _timer = Timer.periodic(const Duration(milliseconds: 500), (_) {
      if (!mounted) return;
      setState(() => _dotCount = (_dotCount + 1) % 4);
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  String get _findingText => 'Finding Drivers${'.' * _dotCount}';

  /// ✅ Cancellation originates here
  void _onCancel() {
  widget.bookingData['isCancelled'] = true;

  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute(builder: (_) => const CustomerMainPage()),
    (route) => false,
  );
}

  void _onConfirm() async {
    String priceText = 'RM15';

    try {
      final oLat = (widget.bookingData['originLat'] as num?)?.toDouble();
      final oLng = (widget.bookingData['originLng'] as num?)?.toDouble();
      final dLat = (widget.bookingData['destinationLat'] as num?)?.toDouble();
      final dLng = (widget.bookingData['destinationLng'] as num?)?.toDouble();

      if (oLat != null && oLng != null && dLat != null && dLng != null) {
        final summary = await RouteSummaryService.computeRoute(
          originLat: oLat,
          originLng: oLng,
          destinationLat: dLat,
          destinationLng: dLng,
        );

        final fare = (summary['fare'] as num?)?.toDouble();
        if (fare != null) {
          priceText = 'RM${fare.toStringAsFixed(2)}';
        }
      }
    } catch (_) {
      // keep fallback price
    }

    // ✅ forward cancellation state
    widget.bookingData['isCancelled'] = isCancelled;

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => FoundDriverPage(
          driverName: 'Ali Mohammad',
          carModel: 'Proton Axia',
          rating: 5.0,
          priceText: priceText,
          traits: const ['Friendly', 'Talkative'],
          driverImageAsset: 'assets/images/DriverPicture.png',
          pickup: widget.pickup,
          destination: widget.destination,
          bookingData: widget.bookingData, // ✅ includes isCancelled
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final prettyTime = CustomerInfoProvider.getBookingTime(
      widget.bookingData,
      iso: false,
    );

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

              Text(
                _findingText,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: _ink,
                ),
              ),

              Text(
                'From: ${widget.pickup}\nTo: ${widget.destination}'
                '${prettyTime.isNotEmpty ? '\nBooked: $prettyTime' : ''}',
                style: const TextStyle(fontSize: 14, color: Colors.black54),
              ),

              const SizedBox(height: 12),

              Expanded(
                child: Center(
                  child: Image.asset(
                    'assets/images/MapPicture.png',
                    width: 300,
                    height: 290,
                    fit: BoxFit.cover,
                  ),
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
                  border: Border(top: BorderSide(color: _ink, width: _stroke)),
                ),
                padding: const EdgeInsets.only(top: 10),
                child: ValueListenableBuilder<UserData>(
                  valueListenable: UserStore.user,
                  builder: (_, data, __) => Text(
                    'Balance: ${data.balanceText}',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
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

class _LogoImage extends StatelessWidget {
  const _LogoImage();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 53,
      child: Image.asset('assets/images/JomRideLogo.png'),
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