import 'package:flutter/material.dart';
import 'driver_ride_request_page.dart';

class DriverHomePage extends StatelessWidget {
  const DriverHomePage({super.key});

  static const List<Map<String, String>> requests = [
    {
      'name': 'Anna',
      'pickup': 'Jalan Bukit Bintang',
      'dropoff': 'KLCC',
    },
    {
      'name': 'Beego',
      'pickup': 'Cheras',
      'dropoff': 'Mid Valley',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 20),
              const Text(
                'Driver Dashboard',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              _buildSummaryCards(),
              const SizedBox(height: 24),
              const Text(
                'New Ride Request',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              ...requests.map(
                (request) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _buildRequestCard(context, request),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: const [
        Text(
          'JomRide',
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
          ),
        ),
        CircleAvatar(
          radius: 22,
          child: Icon(Icons.person),
        ),
      ],
    );
  }

  Widget _buildSummaryCards() {
    return Column(
      children: const [
        Row(
          children: [
            Expanded(
              child: _SummaryCard(
                title: "Today's Earnings",
                value: 'RM 150',
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: _SummaryCard(
                title: 'Ride Completed',
                value: '8',
              ),
            ),
          ],
        ),
        SizedBox(height: 12),
        _SummaryCard(
          title: 'Driver Rating',
          value: '4.9 ★',
          fullWidth: true,
        ),
      ],
    );
  }

  Widget _buildRequestCard(
    BuildContext context,
    Map<String, String> request,
  ) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DriverRideRequestPage(
              customerName: request['name'] ?? '',
              pickup: request['pickup'] ?? '',
              dropoff: request['dropoff'] ?? '',
            ),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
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
            const CircleAvatar(
              radius: 24,
              child: Icon(Icons.person),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    request['name'] ?? '',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${request['pickup']} → ${request['dropoff']}',
                    style: const TextStyle(
                      fontSize: 13,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 18),
          ],
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final bool fullWidth;

  const _SummaryCard({
    required this.title,
    required this.value,
    this.fullWidth = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: fullWidth ? double.infinity : null,
      padding: const EdgeInsets.all(16),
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
              fontSize: 13,
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}