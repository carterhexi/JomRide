import 'package:flutter/material.dart';
import 'package:mae_assignment/Customer/user_store.dart';

class CustomerTopUpPage extends StatefulWidget {
  const CustomerTopUpPage({super.key});

  @override
  State<CustomerTopUpPage> createState() => _CustomerTopUpPageState();
}

class _CustomerTopUpPageState extends State<CustomerTopUpPage> {
  static const double _stroke = 3.0;

  static const List<_TopupMethod> _methods = <_TopupMethod>[
    _TopupMethod('Maybank', Icons.account_balance),
    _TopupMethod('Touch&Go', Icons.nfc),
    _TopupMethod('CIMB', Icons.account_balance),
    _TopupMethod('American Express', Icons.credit_card),
    _TopupMethod('AliPay', Icons.payment),
  ];

  int _selected = 0;
  final TextEditingController _amountCtrl = TextEditingController();

  @override
  void dispose() {
    _amountCtrl.dispose();
    super.dispose();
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

  void _handleCancel() {
    Navigator.of(context).maybePop();
  }

  void _handleTopUp() {
    final raw = _amountCtrl.text.trim();
    if (raw.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter an amount to add')),
      );
      return;
    }

    final amount = double.tryParse(raw);
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Amount must be a positive number')),
      );
      return;
    }

    final user = UserStore.user.value;
    final current = _parseBalance(user.balanceText);

    final double newBalance =
        (current + amount).clamp(0, double.infinity).toDouble();

    final display = _formatBalance(newBalance);

    UserStore.user.value = user.copyWith(balanceText: display);

    final methodName = _methods[_selected].name;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Added RM${amount.round()} via $methodName')),
    );

    Navigator.of(context).maybePop();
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
                'Top Up',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: Colors.black,
                ),
              ),

              const SizedBox(height: 14),

              Material(
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  side: const BorderSide(width: _stroke, color: Colors.black),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _methods.length,
                  separatorBuilder: (_, __) =>
                      const Divider(height: 0, thickness: 1),
                  itemBuilder: (_, index) {
                    final m = _methods[index];
                    final selected = index == _selected;
                    return InkWell(
                      onTap: () => setState(() => _selected = index),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 12),
                        color:
                            selected ? Colors.black12 : Colors.transparent,
                        child: Row(
                          children: [
                            Icon(m.icon, color: Colors.black87),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                m.name,
                                style: const TextStyle(fontSize: 16),
                              ),
                            ),
                            if (selected)
                              const Icon(
                                Icons.check_circle,
                                color: Colors.green,
                                size: 20,
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 16),

              const Text(
                'Amount (RM):',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),

              Material(
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  side: const BorderSide(width: _stroke, color: Colors.black),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  child: TextField(
                    controller: _amountCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      isDense: true,
                      hintText: 'e.g., 10',
                      border: InputBorder.none,
                    ),
                  ),
                ),
              ),

              const Spacer(),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _OutlinedPillButton(
                    label: 'Cancel',
                    onTap: _handleCancel,
                  ),
                  _OutlinedPillButton(
                    label: 'Top Up',
                    onTap: _handleTopUp,
                  ),
                ],
              ),

              const SizedBox(height: 12),

              Container(
                decoration: const BoxDecoration(
                  border:
                      Border(top: BorderSide(color: Colors.black, width: _stroke)),
                ),
                padding: const EdgeInsets.only(top: 10),
                child: ValueListenableBuilder<UserData>(
                  valueListenable: UserStore.user,
                  builder: (_, data, __) => RichText(
                    text: TextSpan(
                      style: const TextStyle(color: Colors.black, fontSize: 16),
                      children: [
                        const TextSpan(
                          text: 'Balance: ',
                          style:
                              TextStyle(color: Color(0xFF444444)),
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

class _TopupMethod {
  const _TopupMethod(this.name, this.icon);
  final String name;
  final IconData icon;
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
          padding:
              const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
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