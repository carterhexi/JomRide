import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'Driver/driver_service.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _accountFormKey = GlobalKey<FormState>();
  final _profileFormKey = GlobalKey<FormState>();

  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();

  final _name = TextEditingController();
  final _vehicle = TextEditingController();
  final _plateNumber = TextEditingController();
  final _color = TextEditingController();
  final _workingArea = TextEditingController();

  String selectedRole = '';
  bool accountCreated = false;
  bool _busy = false;
  String? _uid;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    _name.dispose();
    _vehicle.dispose();
    _plateNumber.dispose();
    _color.dispose();
    _workingArea.dispose();
    super.dispose();
  }

  Future<void> _createAccount() async {
    if (!_accountFormKey.currentState!.validate()) return;

    if (selectedRole.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a role')),
      );
      return;
    }

    setState(() => _busy = true);

    try {
      final credential =
          await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _email.text.trim(),
        password: _password.text.trim(),
      );

      _uid = credential.user?.uid;

      if (!mounted) return;

      if (selectedRole == 'Driver') {
        setState(() {
          accountCreated = true;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Account created. Please complete driver profile.'),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$selectedRole registration coming soon')),
        );
      }
    } on FirebaseAuthException catch (e) {
      String message = 'Registration failed';

      if (e.code == 'email-already-in-use') {
        message = 'This email is already in use';
      } else if (e.code == 'invalid-email') {
        message = 'Invalid email';
      } else if (e.code == 'weak-password') {
        message = 'Password is too weak';
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _saveDriverProfile() async {
    if (!_profileFormKey.currentState!.validate()) return;
    if (_uid == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Missing user account')),
      );
      return;
    }

    setState(() => _busy = true);

    try {
      await DriverService.createOrUpdateDriverProfile(
        uid: _uid!,
        email: _email.text.trim(),
        name: _name.text.trim(),
        rating: 4.9,
        vehicle: _vehicle.text.trim(),
        plateNumber: _plateNumber.text.trim(),
        color: _color.text.trim(),
        workingArea: _workingArea.text.trim(),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Driver profile saved successfully')),
      );

      Navigator.pop(context);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to save driver profile')),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _roleButton(String role) {
    final selected = selectedRole == role;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            selectedRole = role;
          });
        },
        child: Container(
          height: 50,
          decoration: BoxDecoration(
            color: selected ? Colors.black : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.black12),
          ),
          child: Center(
            child: Text(
              role,
              style: TextStyle(
                color: selected ? Colors.white : Colors.black,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _input(
    TextEditingController controller,
    String label, {
    bool obscureText = false,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      validator: validator ??
          (v) => v == null || v.trim().isEmpty ? 'Required' : null,
      decoration: InputDecoration(
        labelText: label,
        floatingLabelBehavior: FloatingLabelBehavior.always,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final showDriverProfile = selectedRole == 'Driver' && accountCreated;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Register'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const Text(
                'Select Role',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  _roleButton('Driver'),
                  const SizedBox(width: 10),
                  _roleButton('Customer'),
                  const SizedBox(width: 10),
                  _roleButton('Admin'),
                ],
              ),
              const SizedBox(height: 24),

              if (!accountCreated) ...[
                Form(
                  key: _accountFormKey,
                  child: Column(
                    children: [
                      _input(
                        _email,
                        'Email',
                        keyboardType: TextInputType.emailAddress,
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) return 'Required';
                          if (!v.contains('@')) return 'Invalid email';
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      _input(
                        _password,
                        'Password',
                        obscureText: true,
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'Required';
                          if (v.length < 6) return 'Min 6 characters';
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      _input(
                        _confirmPassword,
                        'Confirm Password',
                        obscureText: true,
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'Required';
                          if (v != _password.text) {
                            return 'Password does not match';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: _busy ? null : _createAccount,
                          child: _busy
                              ? const CircularProgressIndicator()
                              : const Text('Continue'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              if (showDriverProfile) ...[
                const SizedBox(height: 8),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Driver Profile',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Form(
                  key: _profileFormKey,
                  child: Column(
                    children: [
                      _input(_name, 'Name'),
                      const SizedBox(height: 12),
                      _input(_vehicle, 'Vehicle'),
                      const SizedBox(height: 12),
                      _input(_plateNumber, 'Plate Number'),
                      const SizedBox(height: 12),
                      _input(_color, 'Car Color'),
                      const SizedBox(height: 12),
                      _input(_workingArea, 'Working Area'),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: _busy ? null : _saveDriverProfile,
                          child: _busy
                              ? const CircularProgressIndicator()
                              : const Text('Register as Driver'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              if (selectedRole == 'Customer' && accountCreated)
                const Padding(
                  padding: EdgeInsets.only(top: 20),
                  child: Text(
                    'Customer profile flow coming soon...',
                    style: TextStyle(color: Colors.black54),
                  ),
                ),

              if (selectedRole == 'Admin' && accountCreated)
                const Padding(
                  padding: EdgeInsets.only(top: 20),
                  child: Text(
                    'Admin profile flow coming soon...',
                    style: TextStyle(color: Colors.black54),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}