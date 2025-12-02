import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '../services/firebase_service.dart';
// FIX: Using explicit package imports to bypass path ambiguity issues.
import 'package:lifeline_app/screens/login_screen.dart';
import 'package:lifeline_app/screens/register_screen.dart';
import 'package:lifeline_app/screens/home_screen.dart';

// --- NEW: Custom Painter for EKG Line ---
// Draws a simple, stylized pulse wave (ECG/EKG line).
class EKGPainter extends CustomPainter {
  final Color color;
  const EKGPainter({this.color = Colors.redAccent});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    final path = Path();
    final h = size.height / 2;
    final w = size.width;

    // Start line flat
    path.moveTo(0, h);

    // Draw simplified pulse wave
    path.lineTo(w * 0.1, h);
    path.lineTo(w * 0.2, h * 0.2);
    path.lineTo(w * 0.3, h * 1.8);
    path.lineTo(w * 0.4, h * 0.6);
    path.lineTo(w * 0.7, h);
    path.lineTo(w, h);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// --- NEW: Custom Heartbeat Animation Widget ---
class HeartbeatAnimation extends StatefulWidget {
  final Widget child;
  const HeartbeatAnimation({super.key, required this.child});

  @override
  State<HeartbeatAnimation> createState() => _HeartbeatAnimationState();
}

class _HeartbeatAnimationState extends State<HeartbeatAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 600), // Faster pulse
      vsync: this,
    )..repeat(reverse: false); // Repeat continuously

    _animation = Tween<double>(begin: 1.0, end: 1.15).animate(
      // Slightly larger pulse
      CurvedAnimation(
        parent: _controller,
        curve: Curves.fastOutSlowIn, // Snappy animation
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Transform.scale(
          scale: _animation.value,
          child: widget.child,
        );
      },
    );
  }
}

// --- Helper widget to handle navigation based on authentication status ---
// MOVED OUTSIDE THE CLASS to prevent 'method not defined' errors
Widget _buildAuthGate(BuildContext context) {
  final firebaseService = Provider.of<FirebaseService>(context);

  return StreamBuilder<User?>(
    stream: firebaseService.authStateChanges,
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) {
        return const Scaffold(
          body: Center(
            child: CircularProgressIndicator(color: Colors.red),
          ),
        );
      }

      if (snapshot.hasData && snapshot.data != null) {
        return HomeScreen(userId: snapshot.data!.uid);
      }

      return const _AnimatedSplashScreen();
    },
  );
}

// --- The actual Welcome/Splash UI based on Figma design ---
// MOVED OUTSIDE THE CLASS
class _AnimatedSplashScreen extends StatefulWidget {
  const _AnimatedSplashScreen();

  @override
  State<_AnimatedSplashScreen> createState() => __AnimatedSplashScreenState();
}

class __AnimatedSplashScreenState extends State<_AnimatedSplashScreen> {
  Widget _buildContent(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/safety_bg.jpg'),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(Colors.black87, BlendMode.darken),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(height: MediaQuery.of(context).padding.top + 50),

              // --- EKG Line and Animated Heart ---
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Left Pulse Line (EKG)
                  SizedBox(
                    width: 60,
                    height: 20,
                    child: const CustomPaint(
                      painter: EKGPainter(color: Colors.redAccent),
                    ),
                  ),

                  const SizedBox(width: 8),

                  // Animated Heart Icon
                  HeartbeatAnimation(
                    child: Icon(
                      Icons.favorite,
                      size: 64,
                      color: Colors.redAccent,
                      shadows: [
                        BoxShadow(
                            color: Colors.red.withOpacity(0.5),
                            blurRadius: 15,
                            offset: const Offset(0, 4)),
                      ],
                    ),
                  ),

                  const SizedBox(width: 8),

                  // Right Pulse Line (EKG)
                  SizedBox(
                    width: 60,
                    height: 20,
                    child: const CustomPaint(
                      painter: EKGPainter(color: Colors.redAccent),
                    ),
                  ),
                ],
              ),
              // --- End EKG System ---

              const SizedBox(height: 10),

              const Text(
                'LifeLine',
                style: TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 1.5,
                  shadows: [
                    Shadow(
                        color: Colors.black,
                        blurRadius: 4,
                        offset: Offset(1, 1)),
                  ],
                ),
              ),
              const Text(
                'Your Safety Companion',
                style: TextStyle(
                    fontSize: 16,
                    color: Colors.white70,
                    fontStyle: FontStyle.italic),
              ),

              const Spacer(), // Pushes content up

              // --- Buttons (Matching Figma Design) ---
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(MaterialPageRoute(
                      builder: (context) => RegisterScreen()));
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  minimumSize: const Size(double.infinity, 55),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25)),
                  padding: const EdgeInsets.all(0),
                  elevation: 8,
                ),
                child: Ink(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Colors.redAccent, Colors.red],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: Container(
                    alignment: Alignment.center,
                    constraints: const BoxConstraints(minHeight: 55),
                    child: const Text(
                      'Create Account',
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: () {
                  Navigator.of(context).push(
                      MaterialPageRoute(builder: (context) => LoginScreen()));
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 55),
                  side: const BorderSide(color: Colors.white, width: 2),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25)),
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  elevation: 0,
                ),
                child: const Text('Log In',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _buildContent(context);
  }
}

// --- WelcomeScreen Class (Entry point from main.dart) ---
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // This calls the AuthGate which determines which screen to show
    return _buildAuthGate(context);
  }
}
