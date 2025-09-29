import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../Family_member/signup_service.dart';
import 'profile_setup.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class Selections extends StatefulWidget {
  final String? email;
  final String? userId;
  const Selections({Key? key, this.email, this.userId}) : super(key: key);

  @override
  State<Selections> createState() => _SelectionsState();
}

class _SelectionsState extends State<Selections> with TickerProviderStateMixin {
  final supabase = Supabase.instance.client;
  bool _isLoading = false;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.forward();
    _debugAuthState();
  }

  void _debugAuthState() {
    final user = supabase.auth.currentUser;
    final session = supabase.auth.currentSession;

    print('=== SELECTIONS SCREEN DEBUG ===');
    print('Current user: ${user?.id}');
    print('User email: ${user?.email}');
    print('Session exists: ${session != null}');
    print('Session token: ${session?.accessToken != null}');
    print('User metadata: ${user?.userMetadata}');
    print('Widget userId: ${widget.userId}');
    print('Widget email: ${widget.email}');
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _saveUserRole(String role) async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Enhanced user detection with multiple retries
      String? userId;
      String? email;
      User? currentUser;

      // First, try to get current user from session
      for (int attempt = 0; attempt < 5; attempt++) {
        currentUser = supabase.auth.currentUser;
        if (currentUser != null) {
          userId = currentUser.id;
          email = currentUser.email;
          break;
        }
        print('Attempt ${attempt + 1}: Waiting for auth state...');
        await Future.delayed(Duration(milliseconds: 500));
      }

      // Fallback to widget parameters if auth user is still null
      if (userId == null && widget.userId != null) {
        userId = widget.userId;
        email = widget.email;
        print('Using fallback userId from widget: $userId');
      }

      // Final validation
      if (userId == null || userId.isEmpty) {
        throw Exception('Authentication failed. User ID not available. Please try signing up again.');
      }

      print('=== ROLE SELECTION DEBUG ===');
      print('Final user ID: $userId');
      print('Final email: $email');
      print('Selected role: $role');
      print('Current user exists: ${currentUser != null}');

      final signupService = SignupService();

      // Enhanced name extraction
      String userName = _extractUserName(currentUser, email);

      // Enhanced gender extraction
      String gender = _extractGender(currentUser);

      print('Extracted userName: $userName');
      print('Extracted gender: $gender');

      // Insert user data with proper error handling
      await signupService.insertUserData(
        userId: userId,
        name: userName,
        email: email ?? '',
        gender: gender,
        role: role,
      );

      print('✅ User role saved successfully');

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => ProfileSetup(role: role),
          ),
        );
      }

    } catch (e) {
      print('❌ Error saving user role: $e');

      if (mounted) {
        String errorMessage = _getErrorMessage(e.toString());

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: Colors.red.shade600,
            duration: Duration(seconds: 5),
            action: SnackBarAction(
              label: 'Retry',
              textColor: Colors.white,
              onPressed: () => _saveUserRole(role),
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  String _extractUserName(User? currentUser, String? email) {
    // Try multiple sources for user name
    if (currentUser?.userMetadata?['full_name'] != null) {
      return currentUser!.userMetadata!['full_name'];
    }

    if (currentUser?.userMetadata?['name'] != null) {
      return currentUser!.userMetadata!['name'];
    }

    // Google sign-in sometimes stores name differently
    if (currentUser?.userMetadata?['display_name'] != null) {
      return currentUser!.userMetadata!['display_name'];
    }

    if (email != null && email.isNotEmpty) {
      return email.split('@')[0].replaceAll('.', ' ').replaceAll('_', ' ');
    }

    return 'User';
  }

  String _extractGender(User? currentUser) {
    if (currentUser?.userMetadata?['gender'] != null) {
      return currentUser!.userMetadata!['gender'];
    }
    return ''; // Empty string for null gender as per schema
  }

  String _getErrorMessage(String error) {
    if (error.contains('Authentication failed')) {
      return 'Authentication session expired. Please sign up again.';
    } else if (error.contains('No user ID available')) {
      return 'User session not found. Please sign up again.';
    } else if (error.contains('duplicate key')) {
      return 'User already exists. Please try logging in instead.';
    } else if (error.contains('foreign key')) {
      return 'Authentication error. Please sign up again.';
    }
    return 'An error occurred. Please try again.';
  }

  Widget _buildRoleCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
    required int delay,
  }) {
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 600),
      tween: Tween(begin: 0.0, end: 1.0),
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 30 * (1 - value)),
          child: Opacity(
            opacity: value,
            child: Container(
              margin: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Material(
                elevation: 8,
                borderRadius: BorderRadius.circular(16),
                shadowColor: Colors.black.withOpacity(0.3),
                child: InkWell(
                  onTap: _isLoading ? null : onTap,
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: LinearGradient(
                        colors: [
                          Colors.yellow.shade400,
                          Colors.yellow.shade600,
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: Row(
                        children: [
                          Container(
                            padding: EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              icon,
                              size: 28,
                              color: Colors.black87,
                            ),
                          ),
                          SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  title,
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.black87,
                                    letterSpacing: -0.5,
                                  ),
                                ),
                                SizedBox(height: 6),
                                Text(
                                  subtitle,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.black.withOpacity(0.7),
                                    fontWeight: FontWeight.w500,
                                    height: 1.3,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              Icons.arrow_forward_ios,
                              size: 16,
                              color: Colors.black87,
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
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF172A6A),
      body: _isLoading
          ? Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF172A6A), Color(0xFF1E3A8A)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: CircularProgressIndicator(
                  color: Colors.yellow.shade400,
                  strokeWidth: 3,
                ),
              ),
              SizedBox(height: 24),
              Text(
                'Setting up your profile...',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      )
          : Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF172A6A), Color(0xFF1E3A8A)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Column(
                children: [
                  SizedBox(height: 40),
                  // Logo Section
                  TweenAnimationBuilder<double>(
                    duration: Duration(milliseconds: 800),
                    tween: Tween(begin: 0.0, end: 1.0),
                    builder: (context, value, child) {
                      return Transform.scale(
                        scale: value,
                        child: Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.3),
                                blurRadius: 20,
                                offset: Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Center(
                            child: Image.asset(
                              'assets/Images/icon.png',
                              width: 80,
                              height: 80,
                            ),
                          ),
                        ),
                      );
                    },
                  ),

                  SizedBox(height: 40),

                  // Title Section
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      children: [
                        Text(
                          'Welcome to MaidMate',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            letterSpacing: -1,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 12),
                        Text(
                          'Choose how you\'d like to get started',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.white.withOpacity(0.8),
                            fontWeight: FontWeight.w400,
                            height: 1.4,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 50),

                  // Role Selection Cards
                  _buildRoleCard(
                    title: 'House Owner',
                    subtitle: 'Find trusted caregivers for your loved ones',
                    icon: Icons.home_rounded,
                    onTap: () => _saveUserRole('house_owner'),
                    delay: 200,
                  ),

                  SizedBox(height: 20),

                  _buildRoleCard(
                    title: 'Caregiver',
                    subtitle: 'Join our trusted network of caregivers',
                    icon: FontAwesomeIcons.handsHolding,
                    onTap: () => _saveUserRole('caregiver'),
                    delay: 400,
                  ),

                  SizedBox(height: 60),

                  SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}