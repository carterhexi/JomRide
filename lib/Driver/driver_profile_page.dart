import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'driver_history_page.dart';
import 'driver_profile_documents_section.dart';
import 'driver_profile_overview_section.dart';
import 'driver_profile_safety_section.dart';
import 'driver_profile_widgets.dart';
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
                  ProfileHeader(
                    onLogout: () async {
                      await FirebaseAuth.instance.signOut();
                      if (context.mounted) {
                        Navigator.of(context).pushNamedAndRemoveUntil(
                          '/',
                          (route) => false,
                        );
                      }
                    },
                  ),
                  const SizedBox(height: 24),

                  DriverProfileOverviewSection(
                    displayName: displayName,
                    rating: rating,
                    totalTrips: totalTrips,
                    displayVehicle: displayVehicle,
                    displayPlateNumber: displayPlateNumber,
                    displayColor: displayColor,
                    displayWorkingArea: displayWorkingArea,
                    isOnline: isOnline,
                    onWorkingStatusChanged: (value) async {
                      await DriverService.updateWorkingStatus(
                        uid: uid,
                        isOnline: value,
                      );
                    },
                  ),

                  const SizedBox(height: 16),

                  ExpandableSection(
                    title: 'Documents',
                    subtitle:
                        'Driver license, insurance, vehicle registration',
                    isExpanded: _showDocuments,
                    onTap: () {
                      setState(() {
                        _showDocuments = !_showDocuments;
                      });
                    },
                    expandedChild: DriverProfileDocumentsSection(
                      currentTitle: currentDocumentTitle,
                      currentUrl: currentDocumentUrl,
                      selectedDocumentIndex: _selectedDocumentIndex,
                      totalDocuments: _documentTitles.length,
                      onPrevious: () {
                        setState(() {
                          _selectedDocumentIndex =
                              (_selectedDocumentIndex -
                                      1 +
                                      _documentTitles.length) %
                                  _documentTitles.length;
                        });
                      },
                      onNext: () {
                        setState(() {
                          _selectedDocumentIndex =
                              (_selectedDocumentIndex + 1) %
                                  _documentTitles.length;
                        });
                      },
                    ),
                  ),

                  const SizedBox(height: 16),

                  ExpandableSection(
                    title: 'Safety Settings',
                    subtitle: 'Emergency support and account safety',
                    isExpanded: _showSafetySettings,
                    onTap: () {
                      setState(() {
                        _showSafetySettings = !_showSafetySettings;
                      });
                    },
                    expandedChild: const DriverProfileSafetySection(),
                  ),

                  const SizedBox(height: 16),

                  ClickableSection(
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
}