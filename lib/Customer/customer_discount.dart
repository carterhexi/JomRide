// lib/Customer/customer_discounts.dart
import 'package:flutter/material.dart';
import 'package:mae_assignment/Customer/user_store.dart';

/// Simple voucher model returned to the caller when "Use" is tapped.
class Voucher {
  Voucher({
    required this.id,
    required this.title,
    required this.description,
    required this.expirationDate, // e.g., "March 3"
    required this.type,           // 'free_ride' | 'flat'
    this.amountRm = 0,            // only used for 'flat'
    this.used = false,
  });

  final String id;
  final String title;
  final String description;
  final String expirationDate;
  final String type;   // 'free_ride' or 'flat'
  final int amountRm;  // e.g., 5 => RM5 off (for 'flat')
  bool used;
}

class CustomerDiscountsPage extends StatefulWidget {
  const CustomerDiscountsPage({
    super.key,
    this.balanceTextOverride,            // optional: leave null to read from UserStore
    this.initialVouchers,                // optional custom list; else default samples
  });

  final String? balanceTextOverride;
  final List<Voucher>? initialVouchers;

  @override
  State<CustomerDiscountsPage> createState() => _CustomerDiscountsPageState();
}

class _CustomerDiscountsPageState extends State<CustomerDiscountsPage> {
  static const double _stroke = 3.0;
  static const _ink = Colors.black;

  late List<Voucher> _vouchers;
  int? _selectedIndex;

  @override
  void initState() {
    super.initState();
    _vouchers = (widget.initialVouchers ??
        <Voucher>[
          Voucher(
            id: 'free-1',
            title: 'Free 1 ride!',
            description:
                'Have a ride without any charges, no matter the distance!',
            expirationDate: 'March 3',
            type: 'free_ride',
          ),
          Voucher(
            id: 'flat-5',
            title: 'RM5 Cash Voucher!',
            description: 'Have a RM5 discount for any rides!',
            expirationDate: 'March 5',
            type: 'flat',
            amountRm: 5,
          ),
        ]);
  }

  void _onCancel() {
    Navigator.of(context).maybePop();
  }

  void _onUse() {
    if (_selectedIndex == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select a voucher to use')),
      );
      return;
    }
    final v = _vouchers[_selectedIndex!];
    if (v.used) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('This voucher is already used')),
      );
      return;
    }

    // Mark locally and return to caller
    setState(() => v.used = true);
    Navigator.of(context).pop<Voucher>(v);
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
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8), // allowed exception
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

              // Title
              const Text(
                'Discounts',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: _ink,
                  height: 1.2,
                ),
              ),

              const SizedBox(height: 12),

              // Voucher list
              Expanded(
                child: _vouchers.isEmpty
                    ? const Center(
                        child: Text(
                          'No vouchers available.',
                          style: TextStyle(fontSize: 16, color: _ink),
                        ),
                      )
                    : ListView.separated(
                        itemCount: _vouchers.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final v = _vouchers[index];
                          final selected = _selectedIndex == index;
                          return _VoucherBubble(
                            voucher: v,
                            selected: selected,
                            onTap: () => setState(() => _selectedIndex = index),
                          );
                        },
                      ),
              ),

              const SizedBox(height: 8),

              // Bottom action row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _OutlinedPillButton(label: 'Cancel', onTap: _onCancel),
                  _OutlinedPillButton(label: 'Use', onTap: _onUse),
                ],
              ),

              const SizedBox(height: 12),

              // Bottom balance bar (reactive to UserStore unless overridden)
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
                          final balanceText =
                              widget.balanceTextOverride ?? data.balanceText;
                          return RichText(
                            text: TextSpan(
                              style: const TextStyle(color: _ink, fontSize: 16),
                              children: [
                                const TextSpan(
                                  text: 'Balance: ',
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

/// Voucher bubble in your outlined style
class _VoucherBubble extends StatelessWidget {
  const _VoucherBubble({
    required this.voucher,
    required this.selected,
    required this.onTap,
  });

  final Voucher voucher;
  final bool selected;
  final VoidCallback onTap;

  static const double _stroke = 3.0;
  static const _ink = Colors.black;

  @override
  Widget build(BuildContext context) {
    final color = selected ? Colors.blueAccent : _ink;

    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        side: BorderSide(width: _stroke, color: color),
        borderRadius: BorderRadius.circular(20),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title (e.g., "Free 1 ride!")
              Text(
                voucher.title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: _ink,
                ),
              ),
              const SizedBox(height: 8),
              // Description
              Text(
                voucher.description,
                style: const TextStyle(fontSize: 16, color: _ink),
              ),
              const SizedBox(height: 8),
              // Expiration
              Text(
                'Expiration Date: ${voucher.expirationDate}',
                style: const TextStyle(fontSize: 14, color: Colors.black54),
              ),
              const SizedBox(height: 6),
              if (voucher.used)
                const Text(
                  'Used',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.redAccent,
                    fontWeight: FontWeight.w700,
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

/// Top-left logo image (plain)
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