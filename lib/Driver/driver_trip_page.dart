import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import 'driver_active_trip_service.dart';
import 'driver_firestore_service.dart';
import 'driver_history_firestore_service.dart';
import 'driver_history_page.dart';
import 'driver_service.dart';
import 'driver_trip_customer_section.dart';
import 'driver_trip_map_section.dart';
import 'driver_trip_route_section.dart';
import 'driver_sos_page.dart';
import 'driver_support_chat_page.dart';

class DriverTripPage extends StatefulWidget {
  const DriverTripPage({super.key});

  @override
  State<DriverTripPage> createState() => _DriverTripPageState();
}

class _DriverTripPageState extends State<DriverTripPage> {
  static const primary = Color(0xFF2563EB);
  static const dark = Color(0xFF334155);
  static const bg = Color(0xFFF5F7FB);

  bool _isCompletingTrip = false;
  bool _isHandlingCancellation = false;
  bool _hasHandledCancellation = false;
  bool _hasNavigatedAway = false;

  Future<void> _goToHistoryPage() async {
    if (!mounted || _hasNavigatedAway) return;
    _hasNavigatedAway = true;

    await Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => const DriverHistoryPage(),
      ),
    );
  }

  Future<void> _completeTrip(
    BuildContext context,
    Map<String, dynamic> trip,
    String uid,
  ) async {
    if (_isCompletingTrip || _isHandlingCancellation) return;

    setState(() => _isCompletingTrip = true);

    try {
      await DriverHistoryFirestoreService.addHistory(
        data: {
          ...trip,
          'rating': 0,
        },
        status: 'completed',
      );

      await DriverService.incrementDriverStats(
        uid: uid,
        fare: (trip['fare'] as num?)?.toDouble() ?? 0.0,
      );

      final requestId = (trip['requestId'] ?? '').toString();
      if (requestId.isNotEmpty) {
        await DriverFirestoreService.updatePendingRequestStatus(
          docId: requestId,
          status: 'completed',
        );
      }

      final String? docId = trip['docId'] as String?;
      if (docId != null && docId.isNotEmpty) {
        await DriverActiveTripService.deleteActiveTrip(docId);
      }

      if (!mounted) return;

      await _goToHistoryPage();
    } catch (e) {
      if (!mounted) return;
      setState(() => _isCompletingTrip = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to complete trip: $e')),
      );
    }
  }

  Future<void> _handleCustomerCancelled(
    BuildContext context,
    Map<String, dynamic> trip,
    Map<String, dynamic> requestData,
  ) async {
    if (_isHandlingCancellation || _hasHandledCancellation) return;

    _hasHandledCancellation = true;
    setState(() => _isHandlingCancellation = true);

    try {
      final ratingValue = (requestData['rating'] as num?)?.toInt() ?? 0;

      final mergedData = {
        ...trip,
        'rating': ratingValue,
        'isCancelled': true,
      };

      await DriverHistoryFirestoreService.addHistory(
        data: mergedData,
        status: 'cancelled',
      );

      final String? activeTripDocId = trip['docId'] as String?;
      if (activeTripDocId != null && activeTripDocId.isNotEmpty) {
        await DriverActiveTripService.deleteActiveTrip(activeTripDocId);
      }

      final requestId = (trip['requestId'] ?? '').toString();
      if (requestId.isNotEmpty) {
        await DriverFirestoreService.updatePendingRequestStatus(
          docId: requestId,
          status: 'cancelled',
          isCancelled: true,
          rating: ratingValue > 0 ? ratingValue : null,
        );
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            ratingValue > 0
                ? 'Customer cancelled the order • Rating: ${ratingValue.toStringAsFixed(2)}'
                : 'Customer cancelled the order',
          ),
        ),
      );

      await _goToHistoryPage();
    } catch (e) {
      if (!mounted) return;
      setState(() => _isHandlingCancellation = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to handle cancelled trip: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = DriverService.currentUid;

    if (uid == null) {
      return const Scaffold(
        body: SafeArea(
          child: Center(child: Text('No logged in driver')),
        ),
      );
    }

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: DriverActiveTripService.activeTripStream(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return _buildErrorState(context, snapshot.error.toString());
            }

            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: primary),
              );
            }

            final docs = snapshot.data?.docs ?? [];

            if (docs.isEmpty) {
              if (_isCompletingTrip || _isHandlingCancellation) {
                return const Center(
                  child: CircularProgressIndicator(color: primary),
                );
              }
              return _buildEmptyState(context);
            }

            final trip = {
              ...docs.first.data(),
              'docId': docs.first.id,
            };

            final requestId = (trip['requestId'] ?? '').toString();
            if (requestId.isEmpty) {
              return _buildErrorState(context, 'Missing requestId');
            }

            return Stack(
              children: [
                StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                  stream: DriverFirestoreService.requestStream(requestId),
                  builder: (context, requestSnapshot) {
                    final requestData = requestSnapshot.data?.data() ?? {};
                    final requestStatus =
                        (requestData['status'] ?? '').toString().toLowerCase();
                    final requestCancelled = requestData['isCancelled'] == true;

                    if ((requestCancelled || requestStatus == 'cancelled') &&
                        !_isHandlingCancellation &&
                        !_hasHandledCancellation) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (mounted) {
                          _handleCustomerCancelled(context, trip, requestData);
                        }
                      });
                    }

                    final fare = (trip['fare'] as num?)?.toDouble() ?? 0.0;

                    final pickupLat = (trip['pickupLat'] as num?)?.toDouble();
                    final pickupLng = (trip['pickupLng'] as num?)?.toDouble();
                    final dropoffLat = (trip['dropoffLat'] as num?)?.toDouble();
                    final dropoffLng = (trip['dropoffLng'] as num?)?.toDouble();

                    final hasMap = pickupLat != null &&
                        pickupLng != null &&
                        dropoffLat != null &&
                        dropoffLng != null;

                    return Column(
                      children: [
                        _buildHeader(),
                        if (hasMap)
                          DriverTripMapSection(
                            pickupLatLng: LatLng(pickupLat, pickupLng),
                            dropoffLatLng: LatLng(dropoffLat, dropoffLng),
                          )
                        else
                          Container(
                            height: 220,
                            width: double.infinity,
                            color: Colors.grey.shade300,
                            child: const Center(child: Text('Map unavailable')),
                          ),
                        Expanded(
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              children: [
                                DriverTripRouteSection(
                                  pickup: (trip['pickup'] as String?) ?? '-',
                                  dropoff: (trip['dropoff'] as String?) ?? '-',
                                  fare: DriverService.formatCurrency(fare),
                                ),
                                const SizedBox(height: 16),
                                DriverTripCustomerSection(
                                  name: (trip['customerName'] as String?) ??
                                      (trip['name'] as String?) ??
                                      '-',
                                  phone: (trip['phone'] as String?) ?? '-',
                                ),
                                const SizedBox(height: 24),
                                _buildActions(context, trip, uid),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
                if (_isCompletingTrip || _isHandlingCancellation)
                  Container(
                    color: Colors.black26,
                    child: const Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Image.asset(
              'assets/images/JomRideLogo.png',
              height: 28,
            ),
          ),
          const Spacer(),
          const Text(
            'Active Trip',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: dark,
            ),
          ),
          const Spacer(),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.local_taxi_outlined,
              size: 56,
              color: Colors.black38,
            ),
            const SizedBox(height: 14),
            const Text(
              'No Active Trip',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: dark,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'There is no active trip for this driver at the moment.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Back'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 56,
              color: Colors.redAccent,
            ),
            const SizedBox(height: 14),
            const Text(
              'Trip failed to load',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: dark,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              error,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Back'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActions(
    BuildContext context,
    Map<String, dynamic> trip,
    String uid,
  ) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _isCompletingTrip || _isHandlingCancellation
                    ? null
                    : () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const DriverSupportChatPage(),
                          ),
                        );
                      },
                icon: const Icon(Icons.support_agent, color: dark),
                label: const Text(
                  'Support',
                  style: TextStyle(
                    color: dark,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  minimumSize: const Size.fromHeight(52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: _isCompletingTrip || _isHandlingCancellation
                    ? null
                    : () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const DriverSosPage(),
                          ),
                        );
                      },
                icon: const Icon(Icons.warning, color: Colors.white),
                label: const Text(
                  'SOS',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: primary,
              minimumSize: const Size.fromHeight(56),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
            onPressed: _isCompletingTrip || _isHandlingCancellation
                ? null
                : () => _completeTrip(context, trip, uid),
            child: _isCompletingTrip
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.4,
                      color: Colors.white,
                    ),
                  )
                : const Text(
                    'Complete Trip',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}