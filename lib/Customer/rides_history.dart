import 'package:flutter/material.dart';
import 'package:mae_assignment/Customer/rides_store.dart';
import 'package:mae_assignment/Customer/user_store.dart';

class RidesHistoryPage extends StatefulWidget {
  const RidesHistoryPage({super.key});

  @override
  State<RidesHistoryPage> createState() => _RidesHistoryPageState();
}

class _RidesHistoryPageState extends State<RidesHistoryPage> {
  static const double _stroke = 3.0;
  static const _ink = Colors.black;

  static const List<String> _months = [
    'January','February','March','April','May','June',
    'July','August','September','October','November','December'
  ];

  String _formatMonthDay(DateTime dt) =>
      '${_months[dt.month - 1]} ${dt.day}';

  DateTime _parseMonthDay(String s) {
    final p = s.split(' ');
    final m = _months.indexOf(p[0]) + 1;
    final d = int.tryParse(p[1]) ?? 1;
    return DateTime(2000, m, d);
  }

  Map<String, List<RideEntry>> _groupByDay(List<RideEntry> items) {
    final map = <String, List<RideEntry>>{};
    for (final e in items) {
      final key = _formatMonthDay(e.date);
      map.putIfAbsent(key, () => []).add(e);
    }

    return Map<String, List<RideEntry>>.fromEntries(
      map.entries.toList()
        ..sort(
          (a, b) =>
              _parseMonthDay(b.key).compareTo(_parseMonthDay(a.key)),
        ),
    );
  }

  void _deleteOne(List<RideEntry> currentList, int index) {
    final removed = currentList[index];
    final next = List<RideEntry>.from(currentList)..removeAt(index);
    RidesStore.rides.value = next;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Ride deleted'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            final undo =
                List<RideEntry>.from(RidesStore.rides.value)..add(removed);
            undo.sort((a, b) => b.date.compareTo(a.date));
            RidesStore.rides.value = undo;
          },
        ),
      ),
    );
  }

  void _deleteAll() {
    if (RidesStore.rides.value.isEmpty) return;

    final backup = List<RideEntry>.from(RidesStore.rides.value);
    RidesStore.rides.value = <RideEntry>[];

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('All history deleted'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            RidesStore.rides.value = backup;
          },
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

              const Text(
                'History',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: _ink,
                ),
              ),

              const SizedBox(height: 12),

              Expanded(
                child: ValueListenableBuilder<List<RideEntry>>(
                  valueListenable: RidesStore.rides,
                  builder: (_, list, __) {
                    final items = List<RideEntry>.from(list)
                      ..sort((a, b) => b.date.compareTo(a.date));

                    if (items.isEmpty) {
                      return const Center(
                        child: Text(
                          'No rides yet.',
                          style:
                              TextStyle(fontSize: 16, color: _ink),
                        ),
                      );
                    }

                    final sections = _groupByDay(items);

                    return ListView(
                      children: [
                        for (final section in sections.entries) ...[
                          Padding(
                            padding:
                                const EdgeInsets.only(top: 8, bottom: 6),
                            child: Text(
                              section.key,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: _ink,
                              ),
                            ),
                          ),
                          ...section.value.map((e) {
                            final idx = items.indexOf(e);
                            return Padding(
                              padding:
                                  const EdgeInsets.only(bottom: 10),
                              child: _RideBubble(
                                entry: e,
                                onDelete: () =>
                                    _deleteOne(items, idx),
                              ),
                            );
                          }),
                        ],
                      ],
                    );
                  },
                ),
              ),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _OutlinedPillButton(
                    label: 'Cancel',
                    onTap: () => Navigator.of(context).maybePop(),
                  ),
                  _OutlinedPillButton(
                    label: 'Delete',
                    onTap: _deleteAll,
                  ),
                ],
              ),

              const SizedBox(height: 12),

              Container(
                decoration: const BoxDecoration(
                  border:
                      Border(top: BorderSide(color: _ink, width: _stroke)),
                ),
                padding: const EdgeInsets.only(top: 10),
                child: ValueListenableBuilder<UserData>(
                  valueListenable: UserStore.user,
                  builder: (_, data, __) => RichText(
                    text: TextSpan(
                      style:
                          const TextStyle(color: _ink, fontSize: 16),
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

class _RideBubble extends StatelessWidget {
  const _RideBubble({
    required this.entry,
    required this.onDelete,
  });

  final RideEntry entry;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        side: const BorderSide(width: 3, color: Colors.black),
        borderRadius: BorderRadius.circular(20),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onLongPress: onDelete,
        child: Padding(
          padding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${entry.from} to ${entry.to}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Fee: RM${entry.feeRm}',
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 2),
              Text(
                'Ratings: ${entry.ratingText}',
                style: const TextStyle(fontSize: 16),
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
  const _OutlinedPillButton({
    required this.label,
    required this.onTap,
  });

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