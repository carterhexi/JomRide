import 'package:flutter/material.dart';
import 'Customer/customer_main_page.dart'; // keep your existing page

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'JomRide',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.black),
        useMaterial3: true,
        // Global monochrome theme
        inputDecorationTheme: InputDecorationTheme(
          labelStyle: const TextStyle(color: Colors.black, fontWeight: FontWeight.w600),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(28),
            borderSide: const BorderSide(color: Colors.black, width: 3),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(28),
            borderSide: const BorderSide(color: Colors.black, width: 3.2),
          ),
        ),
      ),
      home: const LoginPage(), // ← Login first
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _onSignIn() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      // TODO: Replace this with Firebase Auth sign-in.
      // For now, just simulate and navigate to the customer page.
      await Future.delayed(const Duration(milliseconds: 600));
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const CustomerMainPage()),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const stroke = 3.0;
    const ink = Colors.black;

    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.all(16),
              // Outer phone-like frame (optional but matches the mock)
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(36),
                  border: Border.all(color: ink, width: stroke),
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: ink, width: stroke),
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        // Logo row: "Jom Ride" + car icon silhouette
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: ink, width: stroke),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: const [
                                  Text("Jom", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                                  SizedBox(width: 6),
                                  Text("Ride", style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            const Icon(Icons.directions_car_filled, size: 40, color: ink),
                          ],
                        ),

                        const SizedBox(height: 28),

                        // Big "Log in" title
                        const Text(
                          "Log in",
                          style: TextStyle(
                            fontSize: 34,
                            fontWeight: FontWeight.w900,
                            color: ink,
                            height: 1.1,
                          ),
                        ),

                        const SizedBox(height: 18),

                        // Form fields with pill borders
                        Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const Text(
                                "E-mail",
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: ink),
                              ),
                              const SizedBox(height: 6),
                              TextFormField(
                                controller: _email,
                                keyboardType: TextInputType.emailAddress,
                                validator: (v) {
                                  if (v == null || v.trim().isEmpty) return 'Required';
                                  if (!v.contains('@')) return 'Invalid email';
                                  return null;
                                },
                              ),
                              const SizedBox(height: 16),

                              const Text(
                                "Password",
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: ink),
                              ),
                              const SizedBox(height: 6),
                              TextFormField(
                                controller: _password,
                                obscureText: true,
                                validator: (v) {
                                  if (v == null || v.isEmpty) return 'Required';
                                  if (v.length < 6) return 'Min 6 characters';
                                  return null;
                                },
                              ),

                              const SizedBox(height: 28),

                              // Outlined pill "Sign In" button
                              SizedBox(
                                height: 56,
                                child: OutlinedButton(
                                  style: OutlinedButton.styleFrom(
                                    side: const BorderSide(color: ink, width: stroke),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(28),
                                    ),
                                    foregroundColor: ink,
                                    backgroundColor: Colors.white,
                                  ),
                                  onPressed: _busy ? null : _onSignIn,
                                  child: _busy
                                      ? const SizedBox(
                                          height: 20,
                                          width: 20,
                                          child: CircularProgressIndicator(strokeWidth: 2, color: ink),
                                        )
                                      : const Text(
                                          "Sign In",
                                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                                        ),
                                ),
                              ),

                              // Keep bottom spacing similar to your mock
                              const SizedBox(height: 12),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}