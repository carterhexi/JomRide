import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'admin_main_page.dart'; // Keep this if you use other things from it

class AdminDriverVerificationPage extends StatefulWidget {
  const AdminDriverVerificationPage({super.key});

  @override
  State<AdminDriverVerificationPage> createState() =>
      _AdminDriverVerificationPageState();
}

class _AdminDriverVerificationPageState
    extends State<AdminDriverVerificationPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      // --- FIXED APPBAR ---
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black, // Makes back button and title black
        elevation: 1,
        title: const Text(
          'Driver Verification',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: Container(
            color: const Color(0xFF2563EB), // Blue background for the tabs
            width: double.infinity,
            child: TabBar(
              controller: _tabController,
              indicatorColor: Colors.white,
              indicatorWeight: 3,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white70,
              labelStyle: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
              tabs: const [
                Tab(text: 'Pending'),
                Tab(text: 'Approved'),
                Tab(text: 'Rejected'),
              ],
            ),
          ),
        ),
      ),
      // --------------------
      body: TabBarView(
        controller: _tabController,
        children: const [
          _DriverVerificationList(filter: 'pending'),
          _DriverVerificationList(filter: 'approved'),
          _DriverVerificationList(filter: 'rejected'),
        ],
      ),
    );
  }
}

class _DriverVerificationList extends StatelessWidget {
  final String filter;

  const _DriverVerificationList({required this.filter});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance.collection('drivers').snapshots(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snap.hasError) {
          return Center(child: Text('Error loading data: ${snap.error}'));
        }

        final allDocs = snap.data?.docs ?? [];

        final filteredDocs = allDocs.where((doc) {
          final status = doc.data()['verificationStatus'];

          if (filter == 'approved') return status == 'approved';
          if (filter == 'rejected') return status == 'rejected';

          return status == null || status == 'pending';
        }).toList();

        if (filteredDocs.isEmpty) {
          String message = 'No pending drivers to verify.';
          if (filter == 'approved') message = 'No approved drivers yet.';
          if (filter == 'rejected') message = 'No rejected drivers.';
          return _emptyState(message);
        }

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: filteredDocs.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            return _DriverVerificationCard(doc: filteredDocs[index]);
          },
        );
      },
    );
  }

  Widget _emptyState(String msg) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.check_circle_outline,
            size: 64,
            color: Colors.black26,
          ),
          const SizedBox(height: 12),
          Text(msg, style: const TextStyle(color: Colors.black45)),
        ],
      ),
    );
  }
}

class _DriverVerificationCard extends StatelessWidget {
  final QueryDocumentSnapshot<Map<String, dynamic>> doc;

  const _DriverVerificationCard({required this.doc});

  Future<void> _updateStatus(BuildContext context, String status) async {
    try {
      await FirebaseFirestore.instance.collection('drivers').doc(doc.id).update(
        {'verificationStatus': status},
      );

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Driver ${status == 'approved' ? 'approved ✅' : 'rejected ❌'}',
            ),
            backgroundColor: status == 'approved'
                ? const Color(0xFF22C55E)
                : Colors.red,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error updating status: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = doc.data();
    final name = d['name'] ?? 'Unknown Driver';
    final email = d['email'] ?? '-';
    final vehicle = d['vehicle'] ?? '-';
    final plate = d['plateNumber'] ?? '-';
    final color = d['color'] ?? '-';
    final area = d['workingArea'] ?? '-';
    final status = d['verificationStatus'] as String?;
    final docs = d['documents'] as Map<String, dynamic>? ?? {};

    final isPending = status == null || status == 'pending';
    final isApproved = status == 'approved';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isApproved
              ? const Color(0xFF22C55E).withOpacity(0.4)
              : status == 'rejected'
              ? Colors.red.withOpacity(0.3)
              : Colors.transparent,
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: const Color(0xFF2563EB).withOpacity(0.1),
                  child: Text(
                    name.isNotEmpty ? name[0].toUpperCase() : '?',
                    style: const TextStyle(
                      color: Color(0xFF2563EB),
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      Text(
                        email,
                        style: const TextStyle(
                          color: Colors.black54,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                _StatusBadge(status: status),
              ],
            ),
          ),

          const Divider(height: 1),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _InfoRow(label: 'Vehicle', value: vehicle),
                const SizedBox(height: 6),
                _InfoRow(label: 'Plate Number', value: plate),
                const SizedBox(height: 6),
                _InfoRow(label: 'Color', value: color),
                const SizedBox(height: 6),
                _InfoRow(label: 'Working Area', value: area),
              ],
            ),
          ),

          if (docs.isNotEmpty) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Submitted Documents',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                      color: Colors.black54,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _DocumentItem(
                    label: 'Driver License',
                    url: docs['driverLicenseUrl'] ?? '',
                  ),
                  const SizedBox(height: 8),
                  _DocumentItem(
                    label: 'Insurance',
                    url: docs['insuranceUrl'] ?? '',
                  ),
                  const SizedBox(height: 8),
                  _DocumentItem(
                    label: 'Vehicle Registration',
                    url: docs['vehicleRegistrationUrl'] ?? '',
                  ),
                ],
              ),
            ),
          ],

          if (isPending) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _showConfirmDialog(
                        context,
                        'Reject Driver',
                        'Are you sure you want to reject $name\'s application?',
                        () => _updateStatus(context, 'rejected'),
                        Colors.red,
                      ),
                      icon: const Icon(
                        Icons.close,
                        color: Colors.red,
                        size: 18,
                      ),
                      label: const Text(
                        'Reject',
                        style: TextStyle(color: Colors.red),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.red),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _showConfirmDialog(
                        context,
                        'Approve Driver',
                        'Approve $name\'s driver application?',
                        () => _updateStatus(context, 'approved'),
                        const Color(0xFF22C55E),
                      ),
                      icon: const Icon(
                        Icons.check,
                        size: 18,
                        color: Colors.white,
                      ),
                      label: const Text(
                        'Approve',
                        style: TextStyle(color: Colors.white),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF22C55E),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          if (isApproved) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _showConfirmDialog(
                    context,
                    'Revoke Approval',
                    'Are you sure you want to revoke $name\'s approval?',
                    () => _updateStatus(context, 'rejected'),
                    Colors.red,
                  ),
                  icon: const Icon(Icons.undo, color: Colors.red, size: 18),
                  label: const Text(
                    'Revoke Approval',
                    style: TextStyle(color: Colors.red),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.red),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _showConfirmDialog(
    BuildContext context,
    String title,
    String content,
    VoidCallback onConfirm,
    Color confirmColor,
  ) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: Text(content),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              onConfirm();
            },
            style: ElevatedButton.styleFrom(backgroundColor: confirmColor),
            child: const Text('Confirm', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String? status;

  const _StatusBadge({this.status});

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    String label;

    switch (status) {
      case 'approved':
        bg = const Color(0xFF22C55E).withOpacity(0.1);
        fg = const Color(0xFF22C55E);
        label = 'Approved';
        break;
      case 'rejected':
        bg = Colors.red.withOpacity(0.1);
        fg = Colors.red;
        label = 'Rejected';
        break;
      default:
        bg = const Color(0xFFF59E0B).withOpacity(0.1);
        fg = const Color(0xFFF59E0B);
        label = 'Pending';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 120,
          child: Text(
            label,
            style: const TextStyle(color: Colors.black54, fontSize: 13),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
          ),
        ),
      ],
    );
  }
}

class _DocumentItem extends StatelessWidget {
  final String label;
  final String url;

  const _DocumentItem({required this.label, required this.url});

  @override
  Widget build(BuildContext context) {
    final hasUrl = url.isNotEmpty;
    return Row(
      children: [
        Icon(
          hasUrl ? Icons.check_circle : Icons.cancel,
          size: 16,
          color: hasUrl ? const Color(0xFF22C55E) : Colors.red,
        ),
        const SizedBox(width: 8),
        Expanded(child: Text(label, style: const TextStyle(fontSize: 13))),
        if (hasUrl)
          GestureDetector(
            onTap: () => _showDocumentDialog(context, label, url),
            child: const Text(
              'View',
              style: TextStyle(
                color: Color(0xFF2563EB),
                fontSize: 12,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
      ],
    );
  }

  void _showDocumentDialog(BuildContext context, String title, String url) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            Container(
              height: 300,
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.black12),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  url,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) =>
                      const Center(child: Text('Unable to load image')),
                  loadingBuilder: (_, child, progress) {
                    if (progress == null) return child;
                    return const Center(child: CircularProgressIndicator());
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
