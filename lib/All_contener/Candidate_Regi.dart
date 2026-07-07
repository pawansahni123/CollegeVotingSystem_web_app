import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'dart:ui';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// ★ Yahan apna password set karo — sirf yahi jagah change karna hai
const String _kAppPassword = 'admin123'; // ← Apna password yahan likhein

// ============================================================
// LOCK SCREEN
// App khulne par sabse pehle yeh screen aayegi
// Sahi password daalne ke baad hi Candidate Registration Page
// pe jaane milega
// ============================================================
class CandidateLockScreen extends StatefulWidget {
  const CandidateLockScreen({Key? key}) : super(key: key);

  @override
  State<CandidateLockScreen> createState() => _CandidateLockScreenState();
}

class _CandidateLockScreenState extends State<CandidateLockScreen> with TickerProviderStateMixin {
  final TextEditingController _passwordController = TextEditingController();
  bool _isPasswordVisible = false;
  bool _isWrong = false;
  String _errorMessage = '';

  late AnimationController _fadeController;
  late AnimationController _slideController;
  late AnimationController _shakeController;
  late AnimationController _backgroundController;

  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();

    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 900),
      vsync: this,
    );
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 700),
      vsync: this,
    );
    _shakeController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _backgroundController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeOut),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _slideController, curve: Curves.easeOut));

    _fadeController.forward();
    _slideController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    _shakeController.dispose();
    _backgroundController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // ──────────────────────────────────────────
  // Password verify karna
  // ──────────────────────────────────────────
  void _verifyPassword() {
    final enteredPassword = _passwordController.text;

    if (enteredPassword.isEmpty) {
      _triggerWrongAnimation('Password daalna zaroori hai.');
      return;
    }

    if (enteredPassword == _kAppPassword) {
      // ★ Password sahi hai → Candidate Registration Page pe jaao
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) =>
              const CandidateRegistrationPage(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
          transitionDuration: const Duration(milliseconds: 600),
        ),
      );
    } else {
      _triggerWrongAnimation('Galat password! Dobara try karein.');
    }
  }

  void _triggerWrongAnimation(String message) {
    setState(() {
      _isWrong = true;
      _errorMessage = message;
    });
    _shakeController.forward(from: 0).then((_) {
      _shakeController.reverse();
    });
    _passwordController.clear();

    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _isWrong = false;
          _errorMessage = '';
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // ── Same animated background as CandidateRegistrationPage ──
          _buildAnimatedBackground(),

          // ── Floating Bubbles ──
          _buildFloatingBubbles(),

          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: SlideTransition(
                    position: _slideAnimation,
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 420),
                      padding: const EdgeInsets.all(36),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.3),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 40,
                            spreadRadius: 10,
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(30),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // ── Lock Icon ──
                              Container(
                                width: 90,
                                height: 90,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFF4A90E2),
                                      Color(0xFF9B59B6),
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFF4A90E2)
                                          .withOpacity(0.4),
                                      blurRadius: 20,
                                      offset: const Offset(0, 8),
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.lock_rounded,
                                  color: Colors.white,
                                  size: 48,
                                ),
                              ),

                              const SizedBox(height: 28),

                              // ── Title ──
                              const Text(
                                'Secure Access',
                                style: TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Candidate Registration System',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.white.withOpacity(0.9),
                                ),
                              ),

                              const SizedBox(height: 36),

                              // ── Password Field with shake animation ──
                              AnimatedBuilder(
                                animation: _shakeController,
                                builder: (context, child) {
                                  final sineValue = math.sin(
                                    _shakeController.value * 4 * math.pi,
                                  );
                                  return Transform.translate(
                                    offset: Offset(sineValue * 12, 0),
                                    child: child,
                                  );
                                },
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: _isWrong
                                        ? Colors.red.withOpacity(0.15)
                                        : Colors.white.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(15),
                                    border: Border.all(
                                      color: _isWrong
                                          ? Colors.red.shade400
                                          : Colors.white.withOpacity(0.3),
                                      width: 1.5,
                                    ),
                                  ),
                                  child: TextFormField(
                                    controller: _passwordController,
                                    obscureText: !_isPasswordVisible,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    onFieldSubmitted: (_) => _verifyPassword(),
                                    decoration: InputDecoration(
                                      hintText: 'Password Enter Karein',
                                      hintStyle: TextStyle(
                                        color: _isWrong
                                            ? Colors.red.shade300
                                            : Colors.white.withOpacity(0.6),
                                        fontSize: 16,
                                      ),
                                      prefixIcon: Icon(
                                        Icons.key_rounded,
                                        color: _isWrong
                                            ? Colors.red.shade300
                                            : Colors.white.withOpacity(0.8),
                                        size: 22,
                                      ),
                                      suffixIcon: IconButton(
                                        icon: Icon(
                                          _isPasswordVisible
                                              ? Icons.visibility_off
                                              : Icons.visibility,
                                          color:
                                              Colors.white.withOpacity(0.8),
                                        ),
                                        onPressed: () {
                                          setState(() {
                                            _isPasswordVisible =
                                                !_isPasswordVisible;
                                          });
                                        },
                                      ),
                                      border: InputBorder.none,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                        horizontal: 20,
                                        vertical: 18,
                                      ),
                                    ),
                                  ),
                                ),
                              ),

                              // ── Error Message ──
                              AnimatedSize(
                                duration: const Duration(milliseconds: 300),
                                child: _isWrong
                                    ? Padding(
                                        padding:
                                            const EdgeInsets.only(top: 10),
                                        child: Row(
                                          children: [
                                            const Icon(
                                              Icons.error_outline,
                                              color: Colors.yellowAccent,
                                              size: 16,
                                            ),
                                            const SizedBox(width: 6),
                                            Text(
                                              _errorMessage,
                                              style: const TextStyle(
                                                color: Colors.yellowAccent,
                                                fontSize: 13,
                                              ),
                                            ),
                                          ],
                                        ),
                                      )
                                    : const SizedBox.shrink(),
                              ),

                              const SizedBox(height: 32),

                              // ── Unlock Button ──
                              GestureDetector(
                                onTap: _verifyPassword,
                                child: Container(
                                  width: double.infinity,
                                  height: 60,
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [
                                        Color(0xFF4A90E2),
                                        Color(0xFF9B59B6),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(15),
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(0xFF4A90E2)
                                            .withOpacity(0.4),
                                        blurRadius: 20,
                                        offset: const Offset(0, 10),
                                      ),
                                    ],
                                  ),
                                  child: const Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.lock_open_rounded,
                                        color: Colors.white,
                                        size: 22,
                                      ),
                                      SizedBox(width: 10),
                                      Text(
                                        'Unlock',
                                        style: TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                          letterSpacing: 1,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              const SizedBox(height: 24),

                              // ── Footer Note ──
                              Text(
                                '🔒  Sirf authorized users ke liye',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.white.withOpacity(0.5),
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
          ),
        ],
      ),
    );
  }

  // ── Same background as CandidateRegistrationPage ──
  Widget _buildAnimatedBackground() {
    return AnimatedBuilder(
      animation: _backgroundController,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color.lerp(
                  const Color(0xFF667eea),
                  const Color(0xFF4A90E2),
                  (_backgroundController.value * 0.5).clamp(0.0, 1.0),
                )!,
                Color.lerp(
                  const Color(0xFF764ba2),
                  const Color(0xFF9B59B6),
                  (_backgroundController.value * 0.5).clamp(0.0, 1.0),
                )!,
              ],
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                top: -100,
                left: -100,
                child: Transform.rotate(
                  angle: _backgroundController.value * 2 * math.pi,
                  child: Container(
                    width: 300,
                    height: 300,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          Colors.white.withOpacity(0.1),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: -150,
                right: -150,
                child: Transform.rotate(
                  angle: -_backgroundController.value * 2 * math.pi,
                  child: Container(
                    width: 400,
                    height: 400,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          Colors.white.withOpacity(0.08),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFloatingBubbles() {
    return AnimatedBuilder(
      animation: _backgroundController,
      builder: (context, child) {
        return Stack(
          children: List.generate(5, (index) {
            final offset =
                (index * 0.2 + _backgroundController.value) % 1.0;
            final size = 50.0 + (index * 30.0);
            final left =
                (index * 80.0) % MediaQuery.of(context).size.width;
            return Positioned(
              left: left,
              top: MediaQuery.of(context).size.height * offset,
              child: Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.05),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.1),
                    width: 2,
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}

// ============================================================
// CANDIDATE REGISTRATION PAGE
// (Koi bhi change nahi kiya — bilkul original)
// ============================================================
class CandidateRegistrationPage extends StatefulWidget {
  const CandidateRegistrationPage({Key? key}) : super(key: key);

  @override
  State<CandidateRegistrationPage> createState() =>
      _CandidateRegistrationPageState();
}

class _CandidateRegistrationPageState extends State<CandidateRegistrationPage>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _rollController = TextEditingController();
  final _registrationController = TextEditingController();

  // Firebase instances
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? _selectedSemester;
  String? _selectedBranch;
  bool _isSubmitting = false;

  // Animation Controllers
  late AnimationController _backgroundController;
  late AnimationController _cardController;
  late AnimationController _buttonController;
  late AnimationController _floatingBubblesController;

  // Animations
  late Animation<double> _cardFadeAnimation;
  late Animation<Offset> _cardSlideAnimation;
  late Animation<double> _cardScaleAnimation;
  late Animation<double> _buttonShimmerAnimation;

  final List<String> _semesters = [
    '1st Semester',
    '2nd Semester',
    '3rd Semester',
    '4th Semester',
    '5th Semester',
    '6th Semester',
  ];

  final List<String> _branches = [
    'Computer Science & Engineering',
    'Electronics Engineering',
    'Mechanical Engineering',
    'Civil Engineering',
    'Electrical Engineering',
  ];

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
  }

  void _initializeAnimations() {
    _backgroundController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();

    _cardController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _cardFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _cardController,
        curve: const Interval(0.0, 0.5, curve: Curves.easeIn),
      ),
    );

    _cardSlideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _cardController,
        curve: const Interval(0.2, 0.7, curve: Curves.easeOutCubic),
      ),
    );

    _cardScaleAnimation = Tween<double>(begin: 0.9, end: 1.0).animate(
      CurvedAnimation(
        parent: _cardController,
        curve: const Interval(0.3, 1.0, curve: Curves.elasticOut),
      ),
    );

    _buttonController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat();

    _buttonShimmerAnimation = Tween<double>(begin: -2.0, end: 2.0).animate(
      CurvedAnimation(parent: _buttonController, curve: Curves.linear),
    );

    _floatingBubblesController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();

    _cardController.forward();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _rollController.dispose();
    _registrationController.dispose();
    _backgroundController.dispose();
    _cardController.dispose();
    _buttonController.dispose();
    _floatingBubblesController.dispose();
    super.dispose();
  }

  String _extractSemesterNumber(String semester) {
    return semester.split(' ')[0].replaceAll(RegExp(r'[^0-9]'), '');
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) {
      _showSnackBar(
          'Please fill all required fields correctly', Colors.orange);
      return;
    }

    if (_selectedSemester == null || _selectedBranch == null) {
      _showSnackBar('Please select semester and branch', Colors.orange);
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final semesterNumber = _extractSemesterNumber(_selectedSemester!);

      final result = await _firestore
          .runTransaction<Map<String, dynamic>>((transaction) async {
        final candidatesQuery = await _firestore
            .collection('candidates')
            .where('semester', isEqualTo: semesterNumber)
            .where('branch', isEqualTo: _selectedBranch)
            .get();

        final candidateCount = candidatesQuery.docs.length;

        if (candidateCount >= 5) {
          return {
            'success': false,
            'message':
                'Maximum 5 candidates allowed for $_selectedBranch - $_selectedSemester. Limit reached.',
          };
        }

        final duplicateRollQuery = await _firestore
            .collection('candidates')
            .where('rollNumber',
                isEqualTo: _rollController.text.trim())
            .limit(1)
            .get();

        if (duplicateRollQuery.docs.isNotEmpty) {
          return {
            'success': false,
            'message':
                'A candidate with this roll number is already registered.',
          };
        }

        final duplicateRegQuery = await _firestore
            .collection('candidates')
            .where('registrationNumber',
                isEqualTo: _registrationController.text.trim())
            .limit(1)
            .get();

        if (duplicateRegQuery.docs.isNotEmpty) {
          return {
            'success': false,
            'message':
                'A candidate with this registration number is already registered.',
          };
        }

        final candidateRef =
            _firestore.collection('candidates').doc();

        transaction.set(candidateRef, {
          'candidateId': candidateRef.id,
          'fullName': _nameController.text.trim(),
          'rollNumber': _rollController.text.trim(),
          'registrationNumber': _registrationController.text.trim(),
          'semester': semesterNumber,
          'branch': _selectedBranch,
          'votes': 0,
          'registeredAt': FieldValue.serverTimestamp(),
        });

        return {
          'success': true,
          'message': 'Candidate registered successfully!',
        };
      });

      if (mounted) {
        setState(() => _isSubmitting = false);

        if (result['success']) {
          _showSuccessDialog();
        } else {
          _showSnackBar(result['message'], Colors.red);
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSubmitting = false);
        _showSnackBar('Registration failed: ${e.toString()}', Colors.red);
      }
    }
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              color == Colors.orange
                  ? Icons.warning_amber_rounded
                  : (color == Colors.red
                      ? Icons.error
                      : Icons.check_circle),
              color: Colors.white,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style:
                    const TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.0, end: 1.0),
          duration: const Duration(milliseconds: 500),
          builder: (context, value, child) {
            return Transform.scale(
              scale: value,
              child: AlertDialog(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                backgroundColor: Colors.white,
                contentPadding: const EdgeInsets.all(32),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFF4A90E2),
                            Color(0xFF9B59B6)
                          ],
                        ),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF4A90E2)
                                .withOpacity(0.4),
                            blurRadius: 20,
                            spreadRadius: 5,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.check_circle,
                        size: 60,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Registration Successful!',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF4A90E2),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Candidate registered successfully',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 28),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                          _resetForm();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF4A90E2),
                          padding:
                              const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          elevation: 0,
                        ),
                        child: const Text(
                          'Register Another',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _resetForm() {
    _formKey.currentState?.reset();
    _nameController.clear();
    _rollController.clear();
    _registrationController.clear();
    setState(() {
      _selectedSemester = null;
      _selectedBranch = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          _buildAnimatedBackground(),
          _buildFloatingBubbles(),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                    horizontal: 24, vertical: 40),
                child: FadeTransition(
                  opacity: _cardFadeAnimation,
                  child: SlideTransition(
                    position: _cardSlideAnimation,
                    child: ScaleTransition(
                      scale: _cardScaleAnimation,
                      child: _buildRegistrationCard(),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnimatedBackground() {
    return AnimatedBuilder(
      animation: _backgroundController,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color.lerp(
                  const Color(0xFF667eea),
                  const Color(0xFF4A90E2),
                  (_backgroundController.value * 0.5).clamp(0.0, 1.0),
                )!,
                Color.lerp(
                  const Color(0xFF764ba2),
                  const Color(0xFF9B59B6),
                  (_backgroundController.value * 0.5).clamp(0.0, 1.0),
                )!,
              ],
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                top: -100,
                left: -100,
                child: Transform.rotate(
                  angle:
                      _backgroundController.value * 2 * math.pi,
                  child: Container(
                    width: 300,
                    height: 300,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          Colors.white.withOpacity(0.1),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: -150,
                right: -150,
                child: Transform.rotate(
                  angle:
                      -_backgroundController.value * 2 * math.pi,
                  child: Container(
                    width: 400,
                    height: 400,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          Colors.white.withOpacity(0.08),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFloatingBubbles() {
    return AnimatedBuilder(
      animation: _floatingBubblesController,
      builder: (context, child) {
        return Stack(
          children: List.generate(5, (index) {
            final offset =
                (index * 0.2 + _floatingBubblesController.value) %
                    1.0;
            final size = 50.0 + (index * 30.0);
            final left =
                (index * 80.0) % MediaQuery.of(context).size.width;

            return Positioned(
              left: left,
              top: MediaQuery.of(context).size.height * offset,
              child: Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.05),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.1),
                    width: 2,
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }

  Widget _buildRegistrationCard() {
    return Container(
      constraints: const BoxConstraints(maxWidth: 600),
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: Colors.white.withOpacity(0.3),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 40,
            spreadRadius: 10,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: BackdropFilter(
          filter:
              const ColorFilter.mode(Colors.transparent, BlendMode.src),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Candidate Registration',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Register for college elections',
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.white.withOpacity(0.9),
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 40),

                _buildGlassTextField(
                  controller: _nameController,
                  icon: Icons.person_outline,
                  hint: 'Full Name',
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your full name';
                    }
                    if (value.length < 3) {
                      return 'Name must be at least 3 characters';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),

                _buildGlassTextField(
                  controller: _rollController,
                  icon: Icons.tag,
                  hint: 'Roll Number',
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter roll number';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),

                _buildGlassTextField(
                  controller: _registrationController,
                  icon: Icons.badge_outlined,
                  hint: 'Registration Number',
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter registration number';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),

                _buildGlassDropdown(
                  value: _selectedSemester,
                  items: _semesters,
                  icon: Icons.school_outlined,
                  hint: 'Select Semester',
                  onChanged: (value) =>
                      setState(() => _selectedSemester = value),
                ),
                const SizedBox(height: 20),

                _buildGlassDropdown(
                  value: _selectedBranch,
                  items: _branches,
                  icon: Icons.apartment_outlined,
                  hint: 'Select Branch',
                  onChanged: (value) =>
                      setState(() => _selectedBranch = value),
                ),
                const SizedBox(height: 36),

                _buildSubmitButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGlassTextField({
    required TextEditingController controller,
    required IconData icon,
    required String hint,
    String? Function(String?)? validator,
  }) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 800),
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 20 * (1 - value)),
          child: Opacity(
            opacity: value,
            child: child,
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.15),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: Colors.white.withOpacity(0.3),
            width: 1.5,
          ),
        ),
        child: TextFormField(
          controller: controller,
          validator: validator,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              color: Colors.white.withOpacity(0.6),
              fontSize: 16,
            ),
            prefixIcon: Icon(icon,
                color: Colors.white.withOpacity(0.8), size: 22),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(
                horizontal: 20, vertical: 18),
            errorStyle: const TextStyle(
              color: Colors.yellowAccent,
              fontSize: 12,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGlassDropdown({
    required String? value,
    required List<String> items,
    required IconData icon,
    required String hint,
    required void Function(String?) onChanged,
  }) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 800),
      builder: (context, animValue, child) {
        return Transform.translate(
          offset: Offset(0, 20 * (1 - animValue)),
          child: Opacity(
            opacity: animValue,
            child: child,
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.15),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: Colors.white.withOpacity(0.3),
            width: 1.5,
          ),
        ),
        child: DropdownButtonFormField<String>(
          value: value,
          dropdownColor: const Color(0xFF667eea),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              color: Colors.white.withOpacity(0.6),
              fontSize: 16,
            ),
            prefixIcon: Icon(icon,
                color: Colors.white.withOpacity(0.8), size: 22),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(
                horizontal: 20, vertical: 18),
            errorStyle: const TextStyle(
              color: Colors.yellowAccent,
              fontSize: 12,
            ),
          ),
          icon: Icon(Icons.keyboard_arrow_down,
              color: Colors.white.withOpacity(0.8)),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
          items: items.map((item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Text(item),
            );
          }).toList(),
          onChanged: onChanged,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please select $hint';
            }
            return null;
          },
        ),
      ),
    );
  }

  Widget _buildSubmitButton() {
    final isFormValid = _nameController.text.isNotEmpty &&
        _rollController.text.isNotEmpty &&
        _registrationController.text.isNotEmpty &&
        _selectedSemester != null &&
        _selectedBranch != null;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 1000),
      builder: (context, value, child) {
        return Transform.scale(
          scale: value,
          child: child,
        );
      },
      child: Container(
        width: double.infinity,
        height: 60,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isFormValid
                ? [
                    const Color(0xFF4A90E2),
                    const Color(0xFF9B59B6),
                  ]
                : [
                    Colors.grey.withOpacity(0.3),
                    Colors.grey.withOpacity(0.3),
                  ],
          ),
          borderRadius: BorderRadius.circular(15),
          boxShadow: isFormValid
              ? [
                  BoxShadow(
                    color: const Color(0xFF4A90E2).withOpacity(0.4),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ]
              : [],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: _isSubmitting
                ? null
                : (isFormValid ? _submitForm : null),
            borderRadius: BorderRadius.circular(15),
            child: Center(
              child: _isSubmitting
                  ? const SizedBox(
                      width: 28,
                      height: 28,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 3,
                      ),
                    )
                  : AnimatedBuilder(
                      animation: _buttonShimmerAnimation,
                      builder: (context, child) {
                        return ShaderMask(
                          shaderCallback: (bounds) {
                            return LinearGradient(
                              colors: [
                                Colors.white.withOpacity(0.7),
                                Colors.white,
                                Colors.white.withOpacity(0.7),
                              ],
                              stops: [
                                (_buttonShimmerAnimation.value - 0.5)
                                    .clamp(0.0, 1.0),
                                _buttonShimmerAnimation.value
                                    .clamp(0.0, 1.0),
                                (_buttonShimmerAnimation.value + 0.5)
                                    .clamp(0.0, 1.0),
                              ],
                            ).createShader(bounds);
                          },
                          child: const Text(
                            'Register Candidate',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              letterSpacing: 1,
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ),
        ),
      ),
    );
  }
}