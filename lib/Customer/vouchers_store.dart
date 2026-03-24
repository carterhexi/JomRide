import 'package:flutter/foundation.dart';

class Voucher {
  const Voucher({
    required this.id,
    required this.title,
    required this.description,
    required this.expirationDate,
    required this.amountRm,
  });

  final String id;
  final String title;
  final String description;
  final String expirationDate;
  final int amountRm;
}

class VouchersStore {
  static final ValueNotifier<List<Voucher>> vouchers =
      ValueNotifier(<Voucher>[]);

  static bool _seeded = false;

  static void seedIfEmpty() {
    if (_seeded) return;

    if (vouchers.value.isEmpty) {
      vouchers.value = const <Voucher>[
        Voucher(
          id: 'cash-5',
          title: 'RM5 Cash Voucher!',
          description: 'Increase your balance by RM5.',
          expirationDate: 'March 3',
          amountRm: 5,
        ),
        Voucher(
          id: 'cash-10',
          title: 'RM10 Cash Voucher!',
          description: 'Increase your balance by RM10.',
          expirationDate: 'March 5',
          amountRm: 10,
        ),
      ];
    }

    _seeded = true;
  }
}