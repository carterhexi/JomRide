// lib/Customer/arrived_destination.dart
import 'package:flutter/material.dart';
import 'package:mae_assignment/Customer/customer_main_page.dart';
import 'package:mae_assignment/Customer/user_store.dart';
import 'package:mae_assignment/Customer/rides_store.dart';

class ArrivedDestinationPage extends StatefulWidget {
  const ArrivedDestinationPage({
    super.key,
    required this.currentBalance,   // kept for compatibility; not used for deduction
    required this.fareAmount,       // should already include discounts
    required this.from,
    required this.to,
    this.userName = "Wong",
    this.onCancel,
    this.onDone,
    this.onRatingSubmitted,
    this.arrivedImageAsset = 'assets/images/Arrived.png',
  });

  final double currentBalance; // not used for math now
  final double fareAmount;
  final String from;
  final String to;

  final String userName;
  final VoidCallback? onCancel;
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

  // ------- Helpers for "RM1,000" <-> 1000.0 -------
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
  // -----------------------------------------------

  void _setRating(int v) => setState(() => _rating = v);

  void _handleCancel() {
    (widget.onCancel ?? () => Navigator.of(context).maybePop())();
  }

  void _handleDone() {
    // ✅ Read the latest balance from UserStore, then deduct fareAmount
    final user = UserStore.user.value;
    final currentBal = _parseBalance(user.balanceText);

    // ✅ Define newBalance RIGHT HERE (in-scope)
    final double newBalance =
        (currentBal - widget.fareAmount).clamp(0, double.infinity);
    final String newDisplay = _formatBalance(newBalance);

    // Update UserStore so all pages refresh
    UserStore.user.value = user.copyWith(balanceText: newDisplay);
    UserStore.user.notifyListeners();

    // Append to ride history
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

    // Navigate to main (clear ride flow)
    (widget.onDone ??
        () => Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const CustomerMainPage()),
              (route) => false,
            ))();
  }

  @override
  Widget build(BuildContext context) {
    // ✅ Compute the bottom preview INSIDE build using the LIVE store value
    final user = UserStore.user.value;
    final storeBalance = _parseBalance(user.balanceText);
    final previewAfterFare =
        (storeBalance - widget.fareAmount).clamp(0, double.infinity);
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
                  height: 1.25,
                ),
              ),

              const SizedBox(height: 16),

              // Illustration
              Expanded(
                child: Center(
                  child: Image.asset(
                    widget.arrivedImageAsset,
                    width: 320,
                    height: 260,
                    fit: BoxFit.contain,
                    alignment: Alignment.center,
                  ),
                ),
              ),

              const SizedBox(height: 8),

              // Rating
              const Text('Rate your driver:',
                  style: TextStyle(fontSize: 16, color: _ink)),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: List.generate(5, (i) {
                  final idx = i + 1;
                  final selected = _rating >= idx;
                  return IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    iconSize: 30,
                    splashRadius: 20,
                    onPressed: () => _setRating(idx),
                    icon: Icon(
                      selected ? Icons.star : Icons.star_border,
                      color: selected ? Colors.amber : Colors.black26,
                    ),
                  );
                }),
              ),

              const SizedBox(height: 12),

              // Actions
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _OutlinedPillButton(label: 'Cancel', onTap: _handleCancel),
                  _OutlinedPillButton(label: 'Done', onTap: _handleDone),
                ],
              ),

              const SizedBox(height: 12),

              // Bottom balance bar (preview uses latest store balance)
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
                              text: displayBalance,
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

/// Divider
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

/// Logo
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

/// Outlined pill button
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
