// lib/Customer/customer_discounts.dart
import 'package:flutter/material.dart';
import 'package:mae_assignment/Customer/user_store.dart';
import 'package:mae_assignment/Customer/vouchers_store.dart';

class CustomerDiscountsPage extends StatefulWidget {
  const CustomerDiscountsPage({super.key});

  @override
  State<CustomerDiscountsPage> createState() => _CustomerDiscountsPageState();
}

class _CustomerDiscountsPageState extends State<CustomerDiscountsPage> {
  static const double _stroke = 3.0;
  static const _ink = Colors.black;

  int? _selectedIndex;

  @override
  void initState() {
    super.initState();
    // Seed the two vouchers once per app run
    VouchersStore.seedIfEmpty();
  }

  void _onCancel() => Navigator.of(context).maybePop();

  // --- Balance helpers (kept INSIDE this class; no top-level usage) ---
  double _parseBalance(String text) {
    final s = text.replaceAll('RM', '').replaceAll(',', '').trim();
    return double.tryParse(s) ?? 0.0;
  }

  String _formatBalance(double value) {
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

  /// Use the selected voucher:
  /// - compute newBalance HERE (local scope)
  /// - update UserStore
  /// - remove voucher from VouchersStore so it disappears (and stays gone)
  void _onUse(List<Voucher> currentList) {
    if (_selectedIndex == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select a voucher to use')),
      );
      return;
    }

    // 1) Read the selected voucher
    final usedVoucher = currentList[_selectedIndex!];

    // 2) Compute newBalance HERE (so it's in scope)
    final user = UserStore.user.value;
    final currentBal = _parseBalance(user.balanceText);
    final double newBalance =
        (currentBal + usedVoucher.amountRm).clamp(0, double.infinity);
    final String newDisplay = _formatBalance(newBalance);

    // 3) Update global user balance
    UserStore.user.value = user.copyWith(balanceText: newDisplay);
    UserStore.user.notifyListeners();

    // 4) Remove voucher from the GLOBAL store
    final next = List<Voucher>.from(currentList)..removeAt(_selectedIndex!);
    VouchersStore.vouchers.value = next;
    VouchersStore.vouchers.notifyListeners();

    // Reset selection (list changed)
    _selectedIndex = null;

    // 5) Feedback + pop back
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Applied ${usedVoucher.title}. New balance: $newDisplay')),
    );
    Navigator.of(context).pop<Voucher>(usedVoucher);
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
                'Discounts',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: _ink,
                  height: 1.2,
                ),
              ),

              const SizedBox(height: 12),

              Expanded(
                child: ValueListenableBuilder<List<Voucher>>(
                  valueListenable: VouchersStore.vouchers,
                  builder: (_, list, __) {
                    if (list.isEmpty) {
                      return const Center(
                        child: Text(
                          'No vouchers available.',
                          style: TextStyle(fontSize: 16, color: _ink),
                        ),
                      );
                    }
                    return ListView.separated(
                      itemCount: list.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final v = list[index];
                        final selected = _selectedIndex == index;
                        return _VoucherBubble(
                          voucher: v,
                          selected: selected,
                          onTap: () => setState(() => _selectedIndex = index),
                        );
                      },
                    );
                  },
                ),
              ),

              const SizedBox(height: 8),

              // Bottom actions
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _OutlinedPillButton(label: 'Cancel', onTap: _onCancel),
                  ValueListenableBuilder<List<Voucher>>(
                    valueListenable: VouchersStore.vouchers,
                    builder: (_, list, __) => _OutlinedPillButton(
                      label: 'Use',
                      onTap: () => _onUse(list),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Bottom balance bar
              Container(
                decoration: const BoxDecoration(
                  border: Border(top: BorderSide(color: _ink, width: _stroke)),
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

/// Voucher bubble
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
              Text(
                voucher.title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: _ink,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                voucher.description,
                style: const TextStyle(fontSize: 16, color: _ink),
              ),
              const SizedBox(height: 8),
              Text(
                'Expiration Date: ${voucher.expirationDate}',
                style: const TextStyle(fontSize: 14, color: Colors.black54),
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