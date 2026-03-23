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

  final List<String> _documentTitles = const [
    'Driver License',
    'Insurance',
    'Vehicle Registration',
  ];

  Future<void> _pickAndUploadAvatar(String uid) async {
    final picker = ImagePicker();

    final XFile? file = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );

    if (file == null) return;

    try {
      setState(() {
        _isUploadingAvatar = true;
      });

      final Uint8List bytes = await file.readAsBytes();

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
        const SnackBar(
          content: Text('Profile photo updated'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to upload profile photo: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isUploadingAvatar = false;
        });
      }
    }
  }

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
        child: Stack(
          children: [
            StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
              stream: DriverService.driverStream(uid),
              builder: (context, snapshot) {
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
                final profileImageUrl =
                    (data['profileImageUrl'] as String?)?.trim() ?? '';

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
                      _buildTopBar(context),
                      const SizedBox(height: 24),
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: DriverProfileOverviewSection(
                          displayName: displayName,
                          rating: rating,
                          totalTrips: totalTrips,
                          displayVehicle: displayVehicle,
                          displayPlateNumber: displayPlateNumber,
                          displayColor: displayColor,
                          displayWorkingArea: displayWorkingArea,
                          isOnline: isOnline,
                          profileImageUrl: profileImageUrl,
                          onAvatarTap: () => _pickAndUploadAvatar(uid),
                          onWorkingStatusChanged: (value) async {
                            await DriverService.updateWorkingStatus(
                              uid: uid,
                              isOnline: value,
                            );
                          },
                        ),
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
            if (_isUploadingAvatar)
              Container(
                color: Colors.black26,
                child: const Center(
                  child: CircularProgressIndicator(),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Row(
      children: [
        IconButton(
          onPressed: () {
            Navigator.maybePop(context);
          },
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Color(0xFF334155),
          ),
        ),
        const SizedBox(width: 8),
        Image.asset(
          'assets/images/JomRideLogo.png',
          height: 36,
        ),
        const Spacer(),
        TextButton.icon(
          onPressed: () async {
            await FirebaseAuth.instance.signOut();
            if (context.mounted) {
              Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
            }
          },
          icon: const Icon(
            Icons.logout,
            color: Color(0xFF2563EB),
          ),
          label: const Text(
            'Logout',
            style: TextStyle(
              color: Color(0xFF2563EB),
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}