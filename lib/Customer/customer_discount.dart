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
    VouchersStore.seedIfEmpty();
  }

  void _onCancel() {
    Navigator.of(context).maybePop();
  }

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

  void _onUse(List<Voucher> vouchers) {
    if (_selectedIndex == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select a voucher to use')),
      );
      return;
    }

    final voucher = vouchers[_selectedIndex!];
    final user = UserStore.user.value;

    final currentBal = _parseBalance(user.balanceText);
    final double newBalance =
        (currentBal + voucher.amountRm)
            .clamp(0, double.infinity)
            .toDouble();

    final display = _formatBalance(newBalance);

    UserStore.user.value = user.copyWith(balanceText: display);

    VouchersStore.vouchers.value =
        List<Voucher>.from(vouchers)..removeAt(_selectedIndex!);

    _selectedIndex = null;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Applied ${voucher.title}. New balance: $display')),
    );

    Navigator.of(context).pop<Voucher>(voucher);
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

              const Text(
                'Discounts',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: _ink,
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
                      separatorBuilder: (_, __) =>
                          const SizedBox(height: 12),
                      itemBuilder: (_, index) {
                        final v = list[index];
                        final selected = _selectedIndex == index;

                        return _VoucherBubble(
                          voucher: v,
                          selected: selected,
                          onTap: () =>
                              setState(() => _selectedIndex = index),
                        );
                      },
                    );
                  },
                ),
              ),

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

class _VoucherBubble extends StatelessWidget {
  const _VoucherBubble({
    required this.voucher,
    required this.selected,
    required this.onTap,
  });

  final Voucher voucher;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? Colors.blueAccent : Colors.black;

    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        side: BorderSide(width: 3, color: color),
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
                ),
              ),
              const SizedBox(height: 8),
              Text(
                voucher.description,
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 8),
              Text(
                'Expiration Date: ${voucher.expirationDate}',
                style:
                    const TextStyle(fontSize: 14, color: Colors.black54),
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
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
          ),
        ),
      ),
    );
  }
}