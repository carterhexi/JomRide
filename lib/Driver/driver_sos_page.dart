import 'package:flutter/material.dart';
import 'driver_header.dart';

class DriverSosPage extends StatefulWidget {
  const DriverSosPage({super.key});

  @override
  State<DriverSosPage> createState() => _DriverSosPageState();
}

class _DriverSosPageState extends State<DriverSosPage> {
  final TextEditingController _reasonController = TextEditingController();
  String? _selectedReason;
  bool _isSubmitted = false;

  final List<String> _reasons = const [
    'Unsafe passenger behavior',
    'Road accident',
    'Medical emergency',
    'Vehicle breakdown',
    'Other',
  ];

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  void _submitSos() {
    final customReason = _reasonController.text.trim();

    if ((_selectedReason == null || _selectedReason!.isEmpty) &&
        customReason.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select or enter an emergency reason'),
        ),
      );
      return;
    }

    setState(() {
      _isSubmitted = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool needsCustomText = _selectedReason == 'Other';

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const DriverHeader(
                title: 'SOS',
                showBackButton: true,
              ),
              const SizedBox(height: 20),
              Expanded(
                child: SingleChildScrollView(
                  child: _isSubmitted
                      ? _buildSubmittedState()
                      : _buildFormState(needsCustomText),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFormState(bool needsCustomText) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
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
          const Text(
            'Emergency Report',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Select or enter the reason for this emergency report.',
            style: TextStyle(
              fontSize: 14,
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 20),
          DropdownButtonFormField<String>(
            value: _selectedReason,
            decoration: InputDecoration(
              labelText: 'Emergency Reason',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            items: _reasons.map((reason) {
              return DropdownMenuItem<String>(
                value: reason,
                child: Text(reason),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _selectedReason = value;
              });
            },
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _reasonController,
            minLines: 4,
            maxLines: 6,
            decoration: InputDecoration(
              labelText: needsCustomText
                  ? 'Describe the emergency'
                  : 'Additional details (optional)',
              alignLabelWithHint: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF3E0),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.orange.shade200),
            ),
            child: const Text(
              'If you are in immediate danger, please call 999 immediately.',
              style: TextStyle(
                fontSize: 13,
                color: Colors.black87,
              ),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _submitSos,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(54),
              ),
              child: const Text('Submit Emergency Report'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmittedState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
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
          const CircleAvatar(
            radius: 34,
            child: Icon(Icons.warning_amber_rounded, size: 34),
          ),
          const SizedBox(height: 16),
          const Text(
            'Emergency report submitted',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Your emergency report has been recorded.\n'
            'Please call 999 immediately if you are in immediate danger.\n'
            'JomRide support has been notified.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
              child: const Text('Back'),
            ),
          ),
        ],
      ),
    );
  }
}