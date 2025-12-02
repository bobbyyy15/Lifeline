import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/firebase_service.dart';
import 'login_screen.dart'; // Import LoginScreen explicitly

// --- Reusable Input Field Widget (Stateful for password toggle) ---
// Note: This widget is defined here and reused in LoginScreen
class CustomInputField extends StatefulWidget {
  final TextEditingController controller;
  final String hintText;
  final IconData icon;
  final bool isPassword;
  final TextInputType keyboardType;

  const CustomInputField({
    super.key,
    required this.controller,
    required this.hintText,
    required this.icon,
    this.isPassword = false,
    this.keyboardType = TextInputType.text,
  });

  @override
  State<CustomInputField> createState() => _CustomInputFieldState();
}

class _CustomInputFieldState extends State<CustomInputField> {
  // State to handle password visibility
  late bool _isTextVisible;

  @override
  void initState() {
    super.initState();
    // Start with text shown for all fields, unless it's a password field.
    // If isPassword is true, _isTextVisible starts as false (hidden).
    _isTextVisible = !widget.isPassword;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.7),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white70),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: widget.controller,
        // CRITICAL FIX: Only hide text if (it IS a password field) AND (visibility state is OFF)
        obscureText: widget.isPassword && !_isTextVisible,
        keyboardType: widget.keyboardType,
        style:
            const TextStyle(color: Colors.black87, fontWeight: FontWeight.w500),
        decoration: InputDecoration(
          hintText: widget.hintText,
          hintStyle: TextStyle(color: Colors.grey.shade700),
          prefixIcon: Icon(widget.icon, color: Colors.grey.shade700),
          // FIX 1: Add a toggle button for password visibility
          suffixIcon: widget.isPassword
              ? IconButton(
                  icon: Icon(
                    _isTextVisible
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: Colors.grey.shade700,
                  ),
                  onPressed: () {
                    setState(() {
                      _isTextVisible = !_isTextVisible;
                    });
                  },
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 15),
        ),
      ),
    );
  }
}

// --- Registration Screen ---
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isLoading = false;
  String? _errorMessage;

  // --- Client-Side Validation Helper (Password/Email Rules) ---
  String? _validateForm() {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (_fullNameController.text.isEmpty || email.isEmpty || password.isEmpty) {
      return 'Please fill in all fields.';
    }

    // REQUIREMENT: Password Rule: 8 elements above
    if (password.length < 8) {
      return 'Password must be at least 8 characters long.';
    }

    // REQUIREMENT: Email Rule: must contain @ and .com (or simply .)
    if (!email.contains('@') || !email.contains('.')) {
      return 'Please enter a valid email address (must contain @ and .).';
    }

    return null;
  }

  // --- Form Submission Logic (Rubric 3) ---
  void _handleRegistration(FirebaseService service) async {
    // 3. Run client-side validation first
    final validationError = _validateForm();
    if (validationError != null) {
      setState(() {
        _errorMessage = validationError;
      });
      return;
    }

    setState(() {
      _errorMessage = null;
      _isLoading = true;
    });

    String? resultError;

    try {
      // Rubric 3: Calling the service to create Auth and save data to Firestore
      resultError = await service.registerUser(
        fullName: _fullNameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );
    } catch (e) {
      // Catch any unexpected exceptions during the process
      resultError =
          'An unexpected error occurred during registration. Please try again.';
      // CRITICAL FIX: If an exception occurs, ensure the user is logged out immediately
      // This prevents the user from being unexpectedly authenticated and jumping to Home.
      await service.signOutUser();
    }

    setState(() {
      _isLoading = false;
    });

    // FIX 2: Only navigate on confirmed success (resultError == null)
    if (resultError == null) {
      if (mounted) {
        // --- CRITICAL FIX: Ensure user is signed out and redirected to Login ---
        // 1. Sign out the user (Firebase signs them in automatically after creation)
        // This is necessary to enforce the R -> L flow.
        await service.signOutUser();

        // 2. Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content:
                  Text('Registration successful! Please log in to continue.')),
        );

        // 3. Navigate back to Welcome, then push Login Screen (R -> L Flow)
        Navigator.of(context).pop();

        // We push the Login screen directly to guarantee the redirect.
        Navigator.of(context)
            .push(MaterialPageRoute(builder: (context) => const LoginScreen()));
      }
    } else {
      // Show Firebase error messages (Rubric 3)
      setState(() {
        _errorMessage = resultError;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Access the global FirebaseService instance
    final firebaseService =
        Provider.of<FirebaseService>(context, listen: false);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white,
      ),
      body: Container(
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
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.8),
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
                    'Sign Up',
                    style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: Colors.black),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Create your account to get started',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),

                  const SizedBox(height: 32),

                  // --- Input Fields (Rubric 3) ---
                  CustomInputField(
                    controller: _fullNameController,
                    hintText: 'Full Name',
                    icon: Icons.person_outline,
                  ),
                  const SizedBox(height: 16),
                  CustomInputField(
                    controller: _emailController,
                    hintText: 'Email Address',
                    icon: Icons.mail_outline,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 16),
                  CustomInputField(
                    controller: _passwordController,
                    hintText: 'Password',
                    icon: Icons.lock_outline,
                    isPassword: true,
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

                  // --- Get Started Button ---
                  ElevatedButton(
                    onPressed: _isLoading
                        ? null
                        : () => _handleRegistration(firebaseService),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      minimumSize: const Size(double.infinity, 55),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      elevation: 8,
                    ),
                    child: Text(
                      _isLoading ? 'Processing...' : 'Get Started',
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
