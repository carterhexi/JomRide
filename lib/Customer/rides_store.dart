import 'package:flutter/foundation.dart';

class RideEntry {
  RideEntry({
    required this.date,
    required this.from,
    required this.to,
    required this.feeRm,
    required this.ratingText,
  });

  final DateTime date;
  final String from;
  final String to;
  final int feeRm;
  final String ratingText;
}

class RidesStore {
  static final ValueNotifier<List<RideEntry>> rides =
      ValueNotifier<List<RideEntry>>(<RideEntry>[]);
}