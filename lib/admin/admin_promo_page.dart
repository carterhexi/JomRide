import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'admin_main_page.dart';

class AdminPromoPage extends StatelessWidget {
  const AdminPromoPage({super.key});

  void _showCreatePromoDialog(BuildContext context) {
    final codeCtrl = TextEditingController();
    final discountCtrl = TextEditingController();
    final limitCtrl = TextEditingController();
    String selectedType = 'percentage';

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('Create Promo Code'),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: codeCtrl,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(
                    labelText: 'Promo Code (e.g. SAVE10)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: selectedType,
                  decoration: const InputDecoration(
                    labelText: 'Discount Type',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(
                        value: 'percentage', child: Text('Percentage (%)')),
                    DropdownMenuItem(
                        value: 'fixed', child: Text('Fixed Amount (RM)')),
                  ],
                  onChanged: (v) => setS(() => selectedType = v!),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: discountCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: selectedType == 'percentage'
                        ? 'Discount Percentage'
                        : 'Discount Amount (RM)',
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: limitCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Usage Limit (leave blank = unlimited)',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (codeCtrl.text.trim().isEmpty ||
                    discountCtrl.text.trim().isEmpty) return;

                final discount =
                    double.tryParse(discountCtrl.text.trim()) ?? 0;
                final limit = int.tryParse(limitCtrl.text.trim());

                await FirebaseFirestore.instance.collection('promos').add({
                  'code': codeCtrl.text.trim().toUpperCase(),
                  'type': selectedType,
                  'discount': discount,
                  'usageLimit': limit,
                  'usageCount': 0,
                  'isActive': true,
                  'createdAt': FieldValue.serverTimestamp(),
                });

                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Create'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      appBar: AdminAppBar(
        title: 'Promo Management',
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            tooltip: 'Create Promo',
            onPressed: () => _showCreatePromoDialog(context),
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('promos')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snap.data?.docs ?? [];

          if (docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.local_offer_outlined,
                      size: 72, color: Colors.black26),
                  const SizedBox(height: 12),
                  const Text(
                    'No promo codes yet.',
                    style: TextStyle(color: Colors.black45, fontSize: 15),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: () => _showCreatePromoDialog(context),
                    icon: const Icon(Icons.add),
                    label: const Text('Create First Promo'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2563EB),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          final active = docs.where((d) => d.data()['isActive'] == true).toList();
          final inactive = docs.where((d) => d.data()['isActive'] != true).toList();

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Summary row
                Row(
                  children: [
                    _PromoSummaryChip(
                      label: '${active.length} Active',
                      color: const Color(0xFF22C55E),
                    ),
                    const SizedBox(width: 8),
                    _PromoSummaryChip(
                      label: '${inactive.length} Inactive',
                      color: Colors.grey,
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                if (active.isNotEmpty) ...[
                  const Text(
                    'Active Promos',
                    style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87),
                  ),
                  const SizedBox(height: 10),
                  ...active.map((doc) => _PromoCard(doc: doc)),
                  const SizedBox(height: 16),
                ],

                if (inactive.isNotEmpty) ...[
                  const Text(
                    'Inactive Promos',
                    style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Colors.black45),
                  ),
                  const SizedBox(height: 10),
                  ...inactive.map((doc) => _PromoCard(doc: doc)),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _PromoSummaryChip extends StatelessWidget {
  final String label;
  final Color color;

  const _PromoSummaryChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style:
            TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 13),
      ),
    );
  }
}

class _PromoCard extends StatelessWidget {
  final QueryDocumentSnapshot<Map<String, dynamic>> doc;

  const _PromoCard({required this.doc});

  Future<void> _toggleActive(BuildContext context) async {
    final current = doc.data()['isActive'] == true;
    await FirebaseFirestore.instance
        .collection('promos')
        .doc(doc.id)
        .update({'isActive': !current});
  }

  Future<void> _deletePromo(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Promo'),
        content: Text('Delete promo code "${doc.data()['code']}"?'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await FirebaseFirestore.instance
          .collection('promos')
          .doc(doc.id)
          .delete();
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = doc.data();
    final code = d['code'] ?? '-';
    final type = d['type'] ?? 'percentage';
    final discount = (d['discount'] as num?)?.toDouble() ?? 0.0;
    final usageCount = (d['usageCount'] as num?)?.toInt() ?? 0;
    final usageLimit = (d['usageLimit'] as num?)?.toInt();
    final isActive = d['isActive'] == true;

    final discountText = type == 'percentage'
        ? '${discount.toStringAsFixed(0)}% OFF'
        : 'RM ${discount.toStringAsFixed(2)} OFF';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: isActive
            ? Border.all(color: const Color(0xFF22C55E).withOpacity(0.3))
            : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: isActive
                      ? const Color(0xFF2563EB)
                      : Colors.grey.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  code,
                  style: TextStyle(
                    color: isActive ? Colors.white : Colors.black45,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      discountText,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: isActive
                            ? const Color(0xFF22C55E)
                            : Colors.black45,
                      ),
                    ),
                    Text(
                      usageLimit != null
                          ? 'Used $usageCount / $usageLimit times'
                          : 'Used $usageCount times (unlimited)',
                      style:
                          const TextStyle(color: Colors.black45, fontSize: 12),
                    ),
                  ],
                ),
              ),
              Switch(
                value: isActive,
                onChanged: (_) => _toggleActive(context),
                activeColor: const Color(0xFF22C55E),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (usageLimit != null) ...[
                Expanded(
                  child: LinearProgressIndicator(
                    value: usageLimit > 0 ? usageCount / usageLimit : 0,
                    backgroundColor:
                        const Color(0xFF2563EB).withOpacity(0.1),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                        Color(0xFF2563EB)),
                    minHeight: 4,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 12),
              ],
              TextButton.icon(
                onPressed: () => _deletePromo(context),
                icon: const Icon(Icons.delete_outline,
                    color: Colors.red, size: 16),
                label: const Text('Delete',
                    style: TextStyle(color: Colors.red, fontSize: 12)),
                style: TextButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
