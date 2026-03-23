import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'driver_history_page.dart';
import 'driver_service.dart';

class DriverProfilePage extends StatefulWidget {
  const DriverProfilePage({super.key});

  @override
  State<DriverProfilePage> createState() => _DriverProfilePageState();
}

class _DriverProfilePageState extends State<DriverProfilePage> {
  bool _showDocuments = false;
  bool _showSafetySettings = false;
  int _selectedDocumentIndex = 0;

  final List<String> _documentTitles = const [
    'Driver License',
    'Insurance',
    'Vehicle Registration',
  ];

  @override
  Widget build(BuildContext context) {
    final uid = DriverService.currentUid;

    if (uid == null) {
      return const Scaffold(
        body: SafeArea(
          child: Center(
            child: Text('No logged in driver'),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: SafeArea(
        child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: DriverService.driverStream(uid),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return const Center(
                child: Text('Failed to load driver profile'),
              );
            }

            final data = snapshot.data?.data() ?? {};
            final documents =
                (data['documents'] as Map<String, dynamic>?) ?? {};

            final name = (data['name'] as String?)?.trim();
            final rating = (data['rating'] as num?)?.toDouble() ?? 0.0;
            final vehicle = (data['vehicle'] as String?)?.trim();
            final plateNumber = (data['plateNumber'] as String?)?.trim();
            final color = (data['color'] as String?)?.trim();
            final workingArea = (data['workingArea'] as String?)?.trim();
            final isOnline = data['isOnline'] as bool? ?? false;
            final totalTrips = (data['totalTrips'] as num?)?.toInt() ?? 0;

            final displayName =
                (name != null && name.isNotEmpty) ? name : 'No Name';
            final displayVehicle =
                (vehicle != null && vehicle.isNotEmpty) ? vehicle : 'Not set';
            final displayPlateNumber =
                (plateNumber != null && plateNumber.isNotEmpty)
                    ? plateNumber
                    : '-';
            final displayColor =
                (color != null && color.isNotEmpty) ? color : '-';
            final displayWorkingArea =
                (workingArea != null && workingArea.isNotEmpty)
                    ? workingArea
                    : 'Not set';

            final documentUrls = [
              (documents['driverLicenseUrl'] as String?) ?? '',
              (documents['insuranceUrl'] as String?) ?? '',
              (documents['vehicleRegistrationUrl'] as String?) ?? '',
            ];

            if (_selectedDocumentIndex >= documentUrls.length) {
              _selectedDocumentIndex = 0;
            }

            final currentDocumentTitle =
                _documentTitles[_selectedDocumentIndex];
            final currentDocumentUrl = documentUrls[_selectedDocumentIndex];

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildHeader(context),
                  const SizedBox(height: 24),
                  const CircleAvatar(
                    radius: 42,
                    child: Icon(Icons.person, size: 42),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    displayName,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    rating > 0
                        ? 'Rating: ${rating.toStringAsFixed(1)} ★'
                        : 'No rating yet',
                    style: const TextStyle(
                      fontSize: 15,
                      color: Colors.black54,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Total Rides: $totalTrips',
                    style: const TextStyle(
                      fontSize: 15,
                      color: Colors.black54,
                    ),
                  ),
                  const SizedBox(height: 24),
                  _buildSectionCard(
                    title: 'Vehicle Information',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Vehicle: $displayVehicle'),
                        const SizedBox(height: 8),
                        Text('Plate Number: $displayPlateNumber'),
                        const SizedBox(height: 8),
                        Text('Color: $displayColor'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildSectionCard(
                    title: 'Working Preferences',
                    child: Column(
                      children: [
                        _buildInfoRow('Working Area', displayWorkingArea),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Working Status',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Switch(
                              value: isOnline,
                              onChanged: (value) async {
                                await DriverService.updateWorkingStatus(
                                  uid: uid,
                                  isOnline: value,
                                );
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildExpandableSection(
                    title: 'Documents',
                    subtitle: 'Driver license, insurance, vehicle registration',
                    isExpanded: _showDocuments,
                    onTap: () {
                      setState(() {
                        _showDocuments = !_showDocuments;
                      });
                    },
                    expandedChild: _buildDocumentsContent(
                      currentTitle: currentDocumentTitle,
                      currentUrl: currentDocumentUrl,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildExpandableSection(
                    title: 'Safety Settings',
                    subtitle: 'Emergency support and account safety',
                    isExpanded: _showSafetySettings,
                    onTap: () {
                      setState(() {
                        _showSafetySettings = !_showSafetySettings;
                      });
                    },
                    expandedChild: _buildSafetySettingsContent(),
                  ),
                  const SizedBox(height: 16),
                  _buildClickableSection(
                    context,
                    title: 'Trip History',
                    subtitle: 'View completed trips',
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const DriverHistoryPage(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'JomRide',
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
          ),
        ),
        TextButton.icon(
          onPressed: () async {
            await FirebaseAuth.instance.signOut();
            if (context.mounted) {
              Navigator.of(context).pushNamedAndRemoveUntil(
                '/',
                (route) => false,
              );
            }
          },
          icon: const Icon(Icons.logout),
          label: const Text('Log Out'),
        ),
      ],
    );
  }

  Widget _buildSectionCard({
    required String title,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            blurRadius: 8,
            color: Colors.black12,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }

  Widget _buildExpandableSection({
    required String title,
    required String subtitle,
    required bool isExpanded,
    required VoidCallback onTap,
    required Widget expandedChild,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            blurRadius: 8,
            color: Colors.black12,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          subtitle,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    isExpanded ? Icons.expand_less : Icons.expand_more,
                  ),
                ],
              ),
            ),
          ),
          if (isExpanded) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(18),
              child: expandedChild,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDocumentsContent({
    required String currentTitle,
    required String currentUrl,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          currentTitle,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            IconButton(
              onPressed: () {
                setState(() {
                  _selectedDocumentIndex =
                      (_selectedDocumentIndex - 1 + _documentTitles.length) %
                          _documentTitles.length;
                });
              },
              icon: const Icon(Icons.arrow_back_ios_new),
            ),
            Expanded(
              child: Container(
                height: 220,
                decoration: BoxDecoration(
                  color: const Color(0xFFF7F7F7),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.black12),
                ),
                child: currentUrl.isNotEmpty
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.network(
                          currentUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) {
                            return const Center(
                              child: Text('Failed to load image'),
                            );
                          },
                        ),
                      )
                    : const Center(
                        child: Text(
                          'No document uploaded',
                          style: TextStyle(color: Colors.black54),
                        ),
                      ),
              ),
            ),
            IconButton(
              onPressed: () {
                setState(() {
                  _selectedDocumentIndex =
                      (_selectedDocumentIndex + 1) % _documentTitles.length;
                });
              },
              icon: const Icon(Icons.arrow_forward_ios),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Center(
          child: Text(
            '${_selectedDocumentIndex + 1} / ${_documentTitles.length}',
            style: const TextStyle(
              fontSize: 13,
              color: Colors.black54,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSafetySettingsContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: const [
        _SafetyItem(
          title: 'Emergency Hotline',
          subtitle: '999',
          icon: Icons.local_phone,
        ),
        SizedBox(height: 12),
        _SafetyItem(
          title: 'Customer Service',
          subtitle: 'Use in-trip support for assistance',
          icon: Icons.support_agent,
        ),
        SizedBox(height: 12),
        _SafetyItem(
          title: 'SOS Guidance',
          subtitle: 'Use SOS button during active trip emergencies',
          icon: Icons.warning_amber_rounded,
        ),
        SizedBox(height: 12),
        _SafetyItem(
          title: 'Account Security',
          subtitle: 'Password and advanced security settings coming soon',
          icon: Icons.lock_outline,
        ),
      ],
    );
  }

  Widget _buildClickableSection(
    BuildContext context, {
    required String title,
    required String subtitle,
    VoidCallback? onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [
            BoxShadow(
              blurRadius: 8,
              color: Colors.black12,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String title, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 15,
            color: Colors.black54,
          ),
        ),
      ],
    );
  }
}

class _SafetyItem extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const _SafetyItem({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(
          radius: 22,
          child: Icon(icon),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 13,
                  color: Colors.black54,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}