// lib/Customer/arrived_destination.dart
import 'package:flutter/material.dart';
import 'package:mae_assignment/Customer/customer_main_page.dart';
import 'package:mae_assignment/Customer/user_store.dart';
import 'package:mae_assignment/Customer/rides_store.dart';
import 'package:mae_assignment/Customer/customer_firestore_service.dart';

class ArrivedDestinationPage extends StatefulWidget {
  const ArrivedDestinationPage({
    super.key,
    required this.currentBalance,
    required this.fareAmount,
    required this.from,
    required this.to,
    required this.bookingData, // ✅ shared booking state
    this.userName = "Wong",
    this.onDone,
    this.onRatingSubmitted,
    this.arrivedImageAsset = 'assets/images/Arrived.png',
  });

  final double currentBalance;
  final double fareAmount;
  final String from;
  final String to;

  /// ✅ shared booking payload (isCancelled, rating)
  final Map<String, dynamic> bookingData;

  final String userName;
  final VoidCallback? onDone;
  final void Function(int rating)? onRatingSubmitted;
  final String arrivedImageAsset;

  @override
  State<ArrivedDestinationPage> createState() => _ArrivedDestinationPageState();
}

class _ArrivedDestinationPageState extends State<ArrivedDestinationPage> {
  static const double _stroke = 3.0;
  static const _ink = Colors.black;

  int _rating = 0; // 0..5

  // ------- Balance helpers -------
  double _parseBalance(String text) {
    final s = text.replaceAll('RM', '').replaceAll(',', '').trim();
    return double.tryParse(s) ?? 0.0;
  }

  String _formatBalance(num value) {
    final rounded = value.round();
    final str = rounded.toString();
    final buf = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      final fromRight = str.length - i;
      buf.write(str[i]);
      if (fromRight > 1 && fromRight % 3 == 1) buf.write(',');
    }
    return 'RM${buf.toString()}';
  }
  // --------------------------------

  void _setRating(int v) => setState(() => _rating = v);

  Future<void> _handleDone() async {
    // ✅ store rating in bookingData
    widget.bookingData['rating'] = _rating;
    widget.bookingData['isCancelled'] ??= false;

    // ✅ SAVE TO FIREBASE (THIS IS THE CORRECT PLACE)
    await CustomerFirestoreService.createRide(widget.bookingData);

    // ✅ update balance
    final user = UserStore.user.value;
    final currentBal = _parseBalance(user.balanceText);
    final double newBalance = (currentBal - widget.fareAmount).clamp(
      0,
      double.infinity,
    );
    final String newDisplay = _formatBalance(newBalance);

    UserStore.user.value = user.copyWith(balanceText: newDisplay);
    UserStore.user.notifyListeners();

    // ✅ append ride history
    final entry = RideEntry(
      date: DateTime.now(),
      from: widget.from,
      to: widget.to,
      feeRm: widget.fareAmount.round(),
      ratingText: _rating > 0 ? 'Rated $_rating★' : 'No rating',
    );

    final next = List<RideEntry>.from(RidesStore.rides.value)..add(entry);
    next.sort((a, b) => b.date.compareTo(a.date));
    RidesStore.rides.value = next;
    RidesStore.rides.notifyListeners();

    widget.onRatingSubmitted?.call(_rating);

    // ✅ go back to main page
    (widget.onDone ??
        () => Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const CustomerMainPage()),
          (route) => false,
        ))();
  }

  @override
  Widget build(BuildContext context) {
    final user = UserStore.user.value;
    final storeBalance = _parseBalance(user.balanceText);
    final previewAfterFare = (storeBalance - widget.fareAmount).clamp(
      0,
      double.infinity,
    );
    final displayBalance = _formatBalance(previewAfterFare);

    return Scaffold(
      backgroundColor: const Color(0xFFE9ECEF),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top bar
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

              const Text(
                "You’ve arrived at your destination!",
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: _ink,
                ),
              ),

              const SizedBox(height: 16),

              Expanded(
                child: Center(
                  child: Image.asset(
                    widget.arrivedImageAsset,
                    width: 320,
                    height: 260,
                    fit: BoxFit.contain,
                  ),
                ),
              ),

              const Text(
                'Rate your driver:',
                style: TextStyle(fontSize: 16, color: _ink),
              ),
              const SizedBox(height: 6),
              Row(
                children: List.generate(5, (i) {
                  final idx = i + 1;
                  return IconButton(
                    iconSize: 30,
                    onPressed: () => _setRating(idx),
                    icon: Icon(
                      _rating >= idx ? Icons.star : Icons.star_border,
                      color: _rating >= idx ? Colors.amber : Colors.black26,
                    ),
                  );
                }),
              ),

              const SizedBox(height: 12),

              // ✅ ONLY Done button
              Align(
                alignment: Alignment.centerRight,
                child: _OutlinedPillButton(label: 'Done', onTap: _handleDone),
              ),

              const SizedBox(height: 12),

              Container(
                decoration: const BoxDecoration(
                  border: Border(
                    top: BorderSide(color: _ink, width: _stroke),
                  ),
                ),
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                  'Balance: $displayBalance',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: _ink,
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

/* ---------- UI helpers ---------- */

class _TopDivider extends StatelessWidget {
  const _TopDivider();
  @override
  Widget build(BuildContext context) {
    return const Divider(thickness: 3);
  }
}

class _LogoImage extends StatelessWidget {
  const _LogoImage();
  @override
  Widget build(BuildContext context) {
    return Image.asset('assets/images/JomRideLogo.png', height: 53);
  }
}

class _OutlinedPillButton extends StatelessWidget {
  const _OutlinedPillButton({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(onPressed: onTap, child: Text(label));
  }
}
