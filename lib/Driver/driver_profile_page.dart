import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../services/storage_service.dart';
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
  bool _isUploadingAvatar = false;

  static const primary = Color(0xFF2563EB);
  static const dark = Color(0xFF334155);
  static const bg = Color(0xFFF5F7FB);

  final List<String> _documentTitles = const [
    'Driver License',
    'Insurance',
    'Vehicle Registration',
  ];

  Future<void> _pickAndUploadAvatar(String uid) async {
    final picker = ImagePicker();

    final file = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );

    if (file == null) return;

    try {
      setState(() => _isUploadingAvatar = true);

      final bytes = await file.readAsBytes();

      final imageUrl = await StorageService.uploadDriverProfileImage(
        uid: uid,
        bytes: bytes,
        fileName: file.name,
      );

      await DriverService.updateDriverProfileImage(
        uid: uid,
        profileImageUrl: imageUrl,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile photo updated')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Upload failed: $e')),
      );
    } finally {
      if (mounted) setState(() => _isUploadingAvatar = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = DriverService.currentUid;

    if (uid == null) {
      return const Scaffold(
        body: SafeArea(child: Center(child: Text('No logged in driver'))),
      );
    }

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: Stack(
          children: [
            StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
              stream: DriverService.driverStream(uid),
              builder: (context, snapshot) {
                final data = snapshot.data?.data() ?? {};
                final documents =
                    (data['documents'] as Map<String, dynamic>?) ?? {};

                final profileImageUrl =
                    (data['profileImageUrl'] as String?) ?? '';

                final documentUrls = [
                  documents['driverLicenseUrl'] ?? '',
                  documents['insuranceUrl'] ?? '',
                  documents['vehicleRegistrationUrl'] ?? '',
                ];

                final currentDocumentTitle =
                    _documentTitles[_selectedDocumentIndex];
                final currentDocumentUrl = documentUrls[_selectedDocumentIndex];

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _buildHeader(context),
                      const SizedBox(height: 20),

                      _buildProfileCard(data, uid, profileImageUrl),

                      const SizedBox(height: 16),

                      ExpandableSection(
                        title: 'Documents',
                        subtitle: 'Driver license, insurance, vehicle registration',
                        isExpanded: _showDocuments,
                        onTap: () => setState(() => _showDocuments = !_showDocuments),
                        expandedChild: DriverProfileDocumentsSection(
                          currentTitle: currentDocumentTitle,
                          currentUrl: currentDocumentUrl,
                          selectedDocumentIndex: _selectedDocumentIndex,
                          totalDocuments: _documentTitles.length,
                          onPrevious: () {
                            setState(() {
                              _selectedDocumentIndex =
                                  (_selectedDocumentIndex - 1 +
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
                        onTap: () => setState(() => _showSafetySettings = !_showSafetySettings),
                        expandedChild: const DriverProfileSafetySection(),
                      ),

                      const SizedBox(height: 16),

                      ClickableSection(
                        title: 'Trip History',
                        subtitle: 'View completed trips',
                        onTap: () {
                          Navigator.push(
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

            if (_isUploadingAvatar)
              Container(
                color: Colors.black45,
                child: const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios_new, color: dark),
        ),
        Expanded(
          child: Image.asset(
            'assets/images/JomRideLogo.png',
            height: 30,
          ),
        ),
        const SizedBox(width: 48),
      ],
    );
  }

  Widget _buildProfileCard(
      Map<String, dynamic> data, String uid, String imageUrl) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(
            blurRadius: 12,
            color: Color(0x14000000),
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: DriverProfileOverviewSection(
        displayName: data['name'] ?? 'Driver',
        rating: (data['rating'] as num?)?.toDouble() ?? 0,
        totalTrips: (data['totalTrips'] as num?)?.toInt() ?? 0,
        displayVehicle: data['vehicle'] ?? '-',
        displayPlateNumber: data['plateNumber'] ?? '-',
        displayColor: data['color'] ?? '-',
        displayWorkingArea: data['workingArea'] ?? '-',
        isOnline: data['isOnline'] ?? false,
        profileImageUrl: imageUrl,
        onAvatarTap: () => _pickAndUploadAvatar(uid),
        onWorkingStatusChanged: (value) {
          DriverService.updateWorkingStatus(uid: uid, isOnline: value);
        },
      ),
    );
  }
}