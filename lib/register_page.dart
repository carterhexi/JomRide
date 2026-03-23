import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'Driver/driver_main_page.dart';
import 'Driver/driver_service.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _vehicle = TextEditingController();
  final TextEditingController _plateNumber = TextEditingController();
  final TextEditingController _color = TextEditingController();
  final TextEditingController _workingArea = TextEditingController();

  final ImagePicker _picker = ImagePicker();

  Uint8List? _driverLicenseBytes;
  Uint8List? _insuranceBytes;
  Uint8List? _vehicleRegistrationBytes;

  String? _driverLicenseName;
  String? _insuranceName;
  String? _vehicleRegistrationName;

  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _name.dispose();
    _vehicle.dispose();
    _plateNumber.dispose();
    _color.dispose();
    _workingArea.dispose();
    super.dispose();
  }

  Future<void> _pickImage(String type) async {
    try {
      final XFile? file = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (file == null) return;

      final bytes = await file.readAsBytes();

      if (!mounted) return;

      setState(() {
        if (type == 'driverLicense') {
          _driverLicenseBytes = bytes;
          _driverLicenseName = file.name;
        } else if (type == 'insurance') {
          _insuranceBytes = bytes;
          _insuranceName = file.name;
        } else if (type == 'vehicleRegistration') {
          _vehicleRegistrationBytes = bytes;
          _vehicleRegistrationName = file.name;
        }
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to pick image: $e';
      });
    }
  }

  Future<String> _uploadDocument({
    required String uid,
    required Uint8List bytes,
    required String fileName,
    required String docType,
  }) async {
    final ext = fileName.split('.').last.toLowerCase();
    final safeExt =
        (ext == 'jpg' || ext == 'jpeg' || ext == 'png') ? ext : 'jpg';

    final ref = FirebaseStorage.instance
        .ref()
        .child('drivers')
        .child(uid)
        .child('documents')
        .child('$docType.$safeExt');

    final metadata = SettableMetadata(
      contentType: safeExt == 'png' ? 'image/png' : 'image/jpeg',
    );

    await ref.putData(bytes, metadata);
    return ref.getDownloadURL();
  }

  Future<void> _registerDriver() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) return;

    if (_driverLicenseBytes == null ||
        _insuranceBytes == null ||
        _vehicleRegistrationBytes == null) {
      setState(() {
        _errorMessage =
            'Please upload all required document images before registering.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    UserCredential? credential;

    try {
      credential =
          await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _email.text.trim(),
        password: _password.text.trim(),
      );

      final uid = credential.user!.uid;

      final driverLicenseUrl = await _uploadDocument(
        uid: uid,
        bytes: _driverLicenseBytes!,
        fileName: _driverLicenseName ?? 'driver_license.jpg',
        docType: 'driver_license',
      );

      final insuranceUrl = await _uploadDocument(
        uid: uid,
        bytes: _insuranceBytes!,
        fileName: _insuranceName ?? 'insurance.jpg',
        docType: 'insurance',
      );

      final vehicleRegistrationUrl = await _uploadDocument(
        uid: uid,
        bytes: _vehicleRegistrationBytes!,
        fileName: _vehicleRegistrationName ?? 'vehicle_registration.jpg',
        docType: 'vehicle_registration',
      );

      await DriverService.createOrUpdateDriverProfile(
        uid: uid,
        email: _email.text.trim(),
        name: _name.text.trim(),
        rating: 0.0,
        vehicle: _vehicle.text.trim(),
        plateNumber: _plateNumber.text.trim(),
        color: _color.text.trim(),
        workingArea: _workingArea.text.trim(),
        driverLicenseUrl: driverLicenseUrl,
        insuranceUrl: insuranceUrl,
        vehicleRegistrationUrl: vehicleRegistrationUrl,
      );

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const DriverMainPage()),
        (route) => false,
      );
    } on FirebaseAuthException catch (e) {
      setState(() {
        if (e.code == 'email-already-in-use') {
          _errorMessage = 'This email is already registered.';
        } else if (e.code == 'invalid-email') {
          _errorMessage = 'Invalid email address.';
        } else if (e.code == 'weak-password') {
          _errorMessage = 'Password is too weak.';
        } else {
          _errorMessage = e.message ?? 'Registration failed.';
        }
      });
    } catch (e) {
      try {
        await credential?.user?.delete();
      } catch (_) {}

      setState(() {
        _errorMessage = 'Registration failed: $e';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String validatorMessage,
    bool obscureText = false,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return validatorMessage;
        }
        if (label == 'Password' && value.trim().length < 6) {
          return 'Password must be at least 6 characters.';
        }
        return null;
      },
    );
  }

  Widget _buildDocumentPicker({
    required String title,
    required Uint8List? imageBytes,
    required String? fileName,
    required VoidCallback onPick,
  }) {
    return Container(
      width: double.infinity,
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
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            height: 180,
            decoration: BoxDecoration(
              color: const Color(0xFFF7F7F7),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.black12),
            ),
            child: imageBytes != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.memory(
                      imageBytes,
                      fit: BoxFit.cover,
                    ),
                  )
                : const Center(
                    child: Text(
                      'No image selected',
                      style: TextStyle(color: Colors.black54),
                    ),
                  ),
          ),
          const SizedBox(height: 10),
          Text(
            fileName ?? 'No file chosen',
            style: const TextStyle(
              fontSize: 13,
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onPick,
              icon: const Icon(Icons.upload_file),
              label: const Text('Upload Image'),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text('Driver Register'),
        centerTitle: true,
        backgroundColor: const Color(0xFFF5F5F5),
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Create Driver Account',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Please complete your account details and upload all required document images.',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 20),
                _buildTextField(
                  controller: _email,
                  label: 'Email',
                  validatorMessage: 'Please enter your email.',
                ),
                const SizedBox(height: 14),
                _buildTextField(
                  controller: _password,
                  label: 'Password',
                  validatorMessage: 'Please enter your password.',
                  obscureText: true,
                ),
                const SizedBox(height: 14),
                _buildTextField(
                  controller: _name,
                  label: 'Full Name',
                  validatorMessage: 'Please enter your name.',
                ),
                const SizedBox(height: 14),
                _buildTextField(
                  controller: _vehicle,
                  label: 'Vehicle',
                  validatorMessage: 'Please enter your vehicle.',
                ),
                const SizedBox(height: 14),
                _buildTextField(
                  controller: _plateNumber,
                  label: 'Plate Number',
                  validatorMessage: 'Please enter your plate number.',
                ),
                const SizedBox(height: 14),
                _buildTextField(
                  controller: _color,
                  label: 'Vehicle Color',
                  validatorMessage: 'Please enter your vehicle color.',
                ),
                const SizedBox(height: 14),
                _buildTextField(
                  controller: _workingArea,
                  label: 'Working Area',
                  validatorMessage: 'Please enter your working area.',
                ),
                const SizedBox(height: 24),
                const Text(
                  'Required Documents',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF3E0),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.orange),
                  ),
                  child: const Text(
                    'Reminder: Upload clear image files only (JPG, JPEG, PNG). '
                    'Blurry, cropped, or unreadable images may delay verification.',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.black87,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                _buildDocumentPicker(
                  title: 'Driver License',
                  imageBytes: _driverLicenseBytes,
                  fileName: _driverLicenseName,
                  onPick: () => _pickImage('driverLicense'),
                ),
                const SizedBox(height: 16),
                _buildDocumentPicker(
                  title: 'Insurance',
                  imageBytes: _insuranceBytes,
                  fileName: _insuranceName,
                  onPick: () => _pickImage('insurance'),
                ),
                const SizedBox(height: 16),
                _buildDocumentPicker(
                  title: 'Vehicle Registration',
                  imageBytes: _vehicleRegistrationBytes,
                  fileName: _vehicleRegistrationName,
                  onPick: () => _pickImage('vehicleRegistration'),
                ),
                const SizedBox(height: 20),
                if (_errorMessage != null) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.red.shade200),
                    ),
                    child: Text(
                      _errorMessage!,
                      style: TextStyle(
                        color: Colors.red.shade700,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _registerDriver,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size.fromHeight(54),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Register as Driver'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}