import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:mae_assignment/Customer/customer_main_page.dart';
import 'package:mae_assignment/Customer/on_road.dart';
import 'package:mae_assignment/Customer/user_store.dart';

class WaitDriverPage extends StatefulWidget {
  const WaitDriverPage({
    super.key,
    required this.pickup,
    required this.destination,
    required this.fareAmount,
    required this.bookingData,
    this.etaText,
    this.distanceText,
  });

  final String pickup;
  final String destination;
  final double fareAmount;
  final Map<String, dynamic> bookingData;
  final String? etaText;
  final String? distanceText;

  @override
  State<WaitDriverPage> createState() => _WaitDriverPageState();
}

class _WaitDriverPageState extends State<WaitDriverPage> {
  static const double _stroke = 3.0;
  static const _ink = Colors.black;

  late final String _eta;
  late final String _distance;

  late final Timer _dotsTimer;
  int _dotCount = 0;

  @override
  void initState() {
    super.initState();

    widget.bookingData['isCancelled'] ??= false;

    final r = Random();
    _eta = widget.etaText ?? '${3 + r.nextInt(8)} min';
    _distance =
        widget.distanceText ?? '${(1 + r.nextDouble() * 7).toStringAsFixed(1)} km';

    _dotsTimer = Timer.periodic(const Duration(milliseconds: 600), (_) {
      if (!mounted) return;
      setState(() => _dotCount = (_dotCount + 1) % 4);
    });
  }

  @override
  void dispose() {
    _dotsTimer.cancel();
    super.dispose();
  }

  String get _title => 'Driver on the way${'.' * _dotCount}';

  void _handleCancel() {
    widget.bookingData['isCancelled'] = true;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const CustomerMainPage()),
      (route) => false,
    );
  }

  void _handleNext() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => OnRoadPage(
          pickup: widget.pickup,
          destination: widget.destination,
          fareAmount: widget.fareAmount,
          bookingData: widget.bookingData,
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
                _title,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: _ink,
                ),
              ),

              const SizedBox(height: 16),

              Expanded(
                child: Center(
                  child: Image.asset(
                    'assets/images/WaitDriver.png',
                    width: 320,
                    height: 260,
                    fit: BoxFit.contain,
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Estimated arrival time: $_eta',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Distance: $_distance',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'From: ${widget.pickup} → To: ${widget.destination}',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _OutlinedPillButton(label: 'Cancel', onTap: _handleCancel),
                  _OutlinedPillButton(label: 'Next', onTap: _handleNext),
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
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }
}