import 'package:flutter/material.dart';
import 'package:mae_assignment/Customer/find_rides.dart';
import 'package:mae_assignment/Customer/user_store.dart';
import 'package:mae_assignment/Booking/customer_info_provider.dart';

class BookRidesPage extends StatefulWidget {
  const BookRidesPage({super.key});

  @override
  State<BookRidesPage> createState() => _BookRidesPageState();
}

class _BookRidesPageState extends State<BookRidesPage> {
  static const double _stroke = 3.0;
  static const _ink = Colors.black;

  final _pickupCtrl = TextEditingController();
  final _destCtrl = TextEditingController();

  @override
  void dispose() {
    _pickupCtrl.dispose();
    _destCtrl.dispose();
    super.dispose();
  }

  void _onCancel() {
    Navigator.of(context).maybePop();
  }

  void _onConfirm() {
  final pickup = _pickupCtrl.text.trim();
  final dest = _destCtrl.text.trim();

  if (pickup.isEmpty || dest.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Please enter both pickup and destination'),
      ),
    );
    return;
  }

  final user = UserStore.user.value;

  final customerPayload = CustomerInfoProvider.fromValues(
    customerId: user.customerId,
    name: user.name,
    phone: user.phone,
    pickup: pickup,
    dropoff: dest,
    bookingTime: DateTime.now().toUtc(),
    bookingTimeIso: true,
  );

  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => FindRidesPage(
        pickup: pickup,
        destination: dest,
        bookingData: customerPayload,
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
                  const _LogoImage(),
                  const Spacer(),
                  // Profile (exception: rounded allowed)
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

              // Title
              const Text(
                'Book Rides',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: _ink,
                  height: 1.2,
                ),
              ),

              const SizedBox(height: 20),

              // Pickup label + field
              const Text(
                'Pickup Point:',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: _ink,
                ),
              ),
              const SizedBox(height: 8),
              _OutlinedSearchField(
                controller: _pickupCtrl,
                hintText: 'Search pickup...',
                onSearchTap: () {
                  // TODO: open place picker for pickup
                },
              ),

              const SizedBox(height: 20),

              // Dashed arrow down
              const _DashedArrow(),

              const SizedBox(height: 20),

              // Destination label + field
              const Text(
                'Destination:',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: _ink,
                ),
              ),
              const SizedBox(height: 8),
              _OutlinedSearchField(
                controller: _destCtrl,
                hintText: 'Search destination...',
                onSearchTap: () {
                  // TODO: open place picker for destination
                },
              ),

              const Spacer(),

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
                        builder: (_, data, __) {
                          return RichText(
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
                          );
                        },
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
      child: Divider(height: 0, thickness: _stroke, color: _ink),
    );
  }
}

/// Top-left logo image (no border)
class _LogoImage extends StatelessWidget {
  const _LogoImage();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 53, // adjust 48–60 to taste
      child: Image.asset('assets/images/JomRideLogo.png', fit: BoxFit.contain),
    );
  }
}

/// Outlined search-like text field with trailing icon
class _OutlinedSearchField extends StatelessWidget {
  const _OutlinedSearchField({
    required this.controller,
    required this.hintText,
    required this.onSearchTap,
  });

  final TextEditingController controller;
  final String hintText;
  final VoidCallback onSearchTap;

  static const double _stroke = 3.0;

  @override
  Widget build(BuildContext context) {
    const _ink = Colors.black;

    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        side: const BorderSide(width: _stroke, color: _ink),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              child: TextField(
                controller: controller,
                decoration: InputDecoration(
                  isDense: true,
                  hintText: hintText,
                  border: InputBorder.none,
                ),
              ),
            ),
          ),
          InkWell(
            onTap: onSearchTap,
            borderRadius: const BorderRadius.only(
              topRight: Radius.circular(20),
              bottomRight: Radius.circular(20),
            ),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Icon(Icons.search, size: 24, color: _ink),
            ),
          ),
        ],
      ),
    );
  }
}

/// Vertical dashed arrow widget
class _DashedArrow extends StatelessWidget {
  const _DashedArrow();

  @override
  Widget build(BuildContext context) {
    const _ink = Colors.black;
    return Column(
      children: [
        // Dashes
        SizedBox(
          height: 36,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(
              4,
              (_) => Container(
                height: 4,
                width: 6,
                decoration: BoxDecoration(
                  color: _ink,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        const Icon(Icons.arrow_downward, size: 36, color: _ink),
      ],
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
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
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
