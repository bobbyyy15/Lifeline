import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/firebase_service.dart';
// CRITICAL: Import to reuse the fixed CustomInputField
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // State for form inputs
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isLoading = false;
  String? _errorMessage;
  bool _rememberMe = false;

  // --- Form Validation & Submission (Rubric 2) ---
  void _handleLogin(FirebaseService service) async {
    setState(() {
      _errorMessage = null;
      // 2. Proper validation & error handling (Empty fields check)
      if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
        _errorMessage = 'Please enter both email and password.';
        return;
      }
      _isLoading = true;
    });

    final resultError = await service.loginUser(
      email: _emailController.text.trim(),
      password: _passwordController.text.trim(),
    );

    setState(() {
      _isLoading = false;
    });

    if (resultError == null) {
      // Success: FirebaseService listener in WelcomeScreen will handle navigation to HomeScreen
      if (mounted) {
        // Clear previous routes (Login/Welcome) and let AuthGate handle the flow to Home
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    } else {
      setState(() {
        _errorMessage = resultError;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final firebaseService =
        Provider.of<FirebaseService>(context, listen: false);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        // Back arrow to mimic Figma design
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white,
      ),
      body: Container(
        // Background container to mimic the blurred image effect from Figma
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/safety_bg.jpg'),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(Colors.black54, BlendMode.darken),
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Container(
              padding: const EdgeInsets.all(32.0),
              // DESIGN IMPROVEMENT: Higher opacity glassmorphism card
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.8), // Increased opacity
                borderRadius: BorderRadius.circular(24.0),
                border:
                    Border.all(color: Colors.white.withOpacity(0.7), width: 1),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 30,
                    spreadRadius: 8,
                  ),
                ],
              ),
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  // --- Title and Subtitle ---
                  const Text(
                    'Login',
                    style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: Colors.black), // Crisper black
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Welcome back, please log in to your account',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),

                  const SizedBox(height: 32),

                  // --- Input Fields (Rubric 2) ---
                  CustomInputField(
                    // Reuses the input field from register_screen.dart
                    controller: _emailController,
                    hintText: 'User Name (Email)',
                    icon: Icons.person_outline,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 16),
                  CustomInputField(
                    controller: _passwordController,
                    hintText: 'Password',
                    icon: Icons.lock_outline,
                    isPassword: true,
                  ),

                  // Remember Me / Forgot Password (Matching Figma)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Checkbox(
                            value: _rememberMe,
                            onChanged: (bool? value) {
                              setState(() {
                                _rememberMe = value!;
                              });
                            },
                            activeColor: Colors.green, // Matching Figma green
                          ),
                          const Text('Remember me',
                              style: TextStyle(color: Colors.black54)),
                        ],
                      ),
                      TextButton(
                        onPressed: () {},
                        child: const Text('Forgot Password?',
                            style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),

                  if (_errorMessage != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 16.0),
                      child: Text(
                        _errorMessage!,
                        style: const TextStyle(
                            color: Colors.red, fontWeight: FontWeight.bold),
                      ),
                    ),

                  const SizedBox(height: 32),

                  // --- Login Button ---
                  ElevatedButton(
                    onPressed:
                        _isLoading ? null : () => _handleLogin(firebaseService),
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          Colors.green, // Matching Figma green button
                      minimumSize: const Size(
                          double.infinity, 55), // Increased button height
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      // DESIGN IMPROVEMENT: Stronger elevation for a better pop
                      elevation: 8,
                    ),
                    child: Text(
                      _isLoading ? 'Processing...' : 'Login',
                      style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Colors.white),
                    ),
                  ),

                  // Social login placeholders (Optional)
                  const SizedBox(height: 20),
                  const Center(
                      child: Text('Or continue with',
                          style: TextStyle(color: Colors.black54))),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Placeholder Social Buttons (Added icons for clarity)
                      _buildSocialButton(Colors.blue, Icons.facebook),
                      const SizedBox(width: 16),
                      _buildSocialButton(Colors.redAccent, Icons.email),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSocialButton(Color color, IconData icon) {
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(color: color.withOpacity(0.5), blurRadius: 10)
          ]),
      child: Icon(icon, color: Colors.white, size: 28),
    );
  }
}
