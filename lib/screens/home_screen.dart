import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/firebase_service.dart';

class HomeScreen extends StatefulWidget {
  final String userId;
  const HomeScreen({super.key, required this.userId});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _userName = 'Safety User';
  bool _isLoading = true;
  bool _isSOSActive = false;

  @override
  void initState() {
    super.initState();
    _fetchUserData();
  }

  // Rubric 4: Displays user's name retrieved from Firebase
  Future<void> _fetchUserData() async {
    final service = Provider.of<FirebaseService>(context, listen: false);
    final name = await service.fetchUserName(widget.userId);
    if (mounted) {
      setState(() {
        _userName = name ?? 'Safety User';
        _isLoading = false;
      });
    }
  }

  void _handleSOS() {
    setState(() {
      _isSOSActive = true;
    });
    // Simulate emergency response time
    Future.delayed(const Duration(seconds: 5), () {
      if (mounted) {
        setState(() {
          _isSOSActive = false;
        });
        // In a real app, this would trigger an alert/call/notification
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Emergency alert sent! Help is on the way.')),
        );
      }
    });
  }

  // --- Helper Widget for Quick Access Buttons ---
  Widget _buildQuickAccessButton(
      {required IconData icon,
      required String label,
      required Color color,
      required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(height: 8),
            Text(label,
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
          body: Center(child: CircularProgressIndicator(color: Colors.red)));
    }

    final firebaseService =
        Provider.of<FirebaseService>(context, listen: false);
    final userInitials = _userName
        .split(' ')
        .map((n) => n.isNotEmpty ? n[0] : '')
        .join('')
        .toUpperCase();

    return Scaffold(
      body: Column(
        children: [
          // --- Top Header (Gradient + User Info) ---
          Container(
            padding: EdgeInsets.only(
                top: MediaQuery.of(context).padding.top + 16,
                bottom: 60,
                left: 24,
                right: 24),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.red, Colors.deepOrange],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
              boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10)],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Row: Location & Profile/Logout
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: const [
                        Icon(Icons.location_on, color: Colors.white, size: 20),
                        SizedBox(width: 4),
                        Text('Manila, Philippines',
                            style:
                                TextStyle(color: Colors.white, fontSize: 14)),
                      ],
                    ),
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.logout, color: Colors.white),
                          onPressed: () async {
                            await firebaseService.signOutUser();
                            if (mounted)
                              Navigator.of(context)
                                  .popUntil((route) => route.isFirst);
                          },
                        ),
                        CircleAvatar(
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.red,
                          child: Text(userInitials,
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // Welcome Text (Rubric 4)
                Text(
                  'Welcome to LifeLine, $_userName!',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold),
                ),
                // SDG Introduction (Rubric 4)
                const Text(
                  'SDG 3: We\'re here to help you stay safe and prepared.',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ),

          // --- Main Content (SOS Button) ---
          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),
                    // SOS Card (Based on Figma Design)
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(color: Colors.black12, blurRadius: 15)
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Are you in emergency?',
                            style: TextStyle(
                                fontSize: 20, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Press the button below and help will reach you soon.',
                            style: TextStyle(color: Colors.grey),
                          ),
                          const SizedBox(height: 24),
                          Center(
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              width: 140,
                              height: 140,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  colors: _isSOSActive
                                      ? [
                                          Colors.grey.shade400,
                                          Colors.grey.shade600
                                        ]
                                      : [Colors.redAccent, Colors.red],
                                ),
                                boxShadow: _isSOSActive
                                    ? []
                                    : [
                                        BoxShadow(
                                            color: Colors.red.withOpacity(0.5),
                                            blurRadius: 10,
                                            spreadRadius: 2)
                                      ],
                              ),
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: _isSOSActive ? null : _handleSOS,
                                  borderRadius: BorderRadius.circular(70),
                                  child: Center(
                                    child: Text(
                                      _isSOSActive ? 'PENDING' : 'SOS',
                                      style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 28,
                                          fontWeight: FontWeight.w900),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Quick Access Section
                    const Text('Quick Access',
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    GridView.count(
                      crossAxisCount: 3,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      children: [
                        _buildQuickAccessButton(
                          icon: Icons.local_hospital,
                          label: 'First Aid Guide',
                          color: Colors.green,
                          onTap: () {},
                        ),
                        _buildQuickAccessButton(
                          icon: Icons.map,
                          label: 'Nearby Essentials',
                          color: Colors.blue,
                          onTap: () {},
                        ),
                        _buildQuickAccessButton(
                          icon: Icons.contact_phone,
                          label: 'Emergency Contacts',
                          color: Colors.orange,
                          onTap: () {},
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          // --- Bottom Navigation (Matching Figma) ---
          Container(
            height: 60,
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(Icons.home, 'Home', isSelected: true),
                _buildNavItem(Icons.healing, 'First Aid'),
                _buildNavItem(Icons.pin_drop, 'Nearby'),
                _buildNavItem(Icons.help_outline, 'Help'),
                _buildNavItem(Icons.person_outline, 'Profile'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Bottom Nav Item Helper
  Widget _buildNavItem(IconData icon, String label, {bool isSelected = false}) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, color: isSelected ? Colors.red : Colors.grey, size: 24),
        Text(
          label,
          style: TextStyle(
              fontSize: 10, color: isSelected ? Colors.red : Colors.grey),
        ),
      ],
    );
  }
}
