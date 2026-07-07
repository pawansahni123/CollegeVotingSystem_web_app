import 'package:college_voting_system/Frunted_code/Homepage.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:math' as math;

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SplashScreen();
        }
        if (snapshot.hasData) {
          return const HomePage();
        }
        return const AuthScreen();
      },
    );
  }
}

// ─────────────────────────────────────────────
// SPLASH SCREEN
// ─────────────────────────────────────────────
class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: const Duration(milliseconds: 1500), vsync: this)..repeat(reverse: true);
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.2).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        color: const Color(0xFF0A0E13),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  return Transform.scale(
                    scale: _scaleAnimation.value,
                    child: Container(
                      padding: const EdgeInsets.all(30),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1CFFD4).withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.rocket_launch_rounded, size: 80, color: Color(0xFF1CFFD4)),
                    ),
                  );
                },
              ),
              const SizedBox(height: 30),
              const CircularProgressIndicator(color: Color(0xFF1CFFD4), strokeWidth: 3),
              const SizedBox(height: 20),
              const Text('Loading...', style: TextStyle(color: Color(0xFF1CFFD4), fontSize: 18, fontWeight: FontWeight.w500)),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// PARTICLE MODEL
// ─────────────────────────────────────────────
class Particle {
  double x, y, size, speed, opacity;
  Particle({
    required this.x,
    required this.y,
    required this.size,
    required this.speed,
    this.opacity = 0.0,
  });
}

// ─────────────────────────────────────────────
// PARTICLE PAINTER
// ─────────────────────────────────────────────
class ParticlePainter extends CustomPainter {
  final List<Particle> particles;
  ParticlePainter(this.particles);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    for (final p in particles) {
      paint.color = Color.fromARGB((p.opacity * 255).toInt(), 28, 255, 212);
      canvas.drawCircle(
        Offset(p.x * size.width, p.y * size.height),
        p.size,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant ParticlePainter oldDelegate) => true;
}

// ─────────────────────────────────────────────
// MAIN AUTH SCREEN (SIGNUP + SIGNIN COMBINED)
// ─────────────────────────────────────────────
class AuthScreen extends StatefulWidget {
  const AuthScreen({Key? key}) : super(key: key);

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> with TickerProviderStateMixin {
  // ── Animation controllers
  late AnimationController _panelCtrl; // diagonal panel flip
  late AnimationController _formCtrl; // form cross-fade
  late AnimationController _particleCtrl; // particle loop
  late AnimationController _cardCtrl; // card entrance

  late Animation<double> _panelAnim;
  late Animation<double> _formAnim;

  // ── Form keys
  final _signupFormKey = GlobalKey<FormState>();
  final _signinFormKey = GlobalKey<FormState>();

  // ── Text controllers for SIGNUP
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  // ── Text controllers for SIGNIN
  final _signinEmailController = TextEditingController();
  final _signinPasswordController = TextEditingController();

  bool _obscurePasswordSignup = true;
  bool _obscureConfirmPasswordSignup = true;
  bool _obscurePasswordSignin = true;
  bool _isLoading = false;
  double _passwordStrength = 0;

  // ── Particles
  final List<Particle> _particles = [];
  final math.Random _rnd = math.Random(42);

  @override
  void initState() {
    super.initState();

    // Panel flip
    _panelCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _panelAnim = CurvedAnimation(
      parent: _panelCtrl,
      curve: Curves.easeInOutCubic,
    );

    // Form crossfade
    _formCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _formAnim = CurvedAnimation(parent: _formCtrl, curve: Curves.easeInOut);

    // Particle ticker
    _particleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();

    // Card entrance
    _cardCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _cardCtrl.forward();

    // Generate particles
    for (int i = 0; i < 35; i++) {
      _particles.add(
        Particle(
          x: _rnd.nextDouble(),
          y: 1.0 + _rnd.nextDouble() * 0.5,
          size: _rnd.nextDouble() * 2.5 + 0.8,
          speed: _rnd.nextDouble() * 0.3 + 0.15,
          opacity: 0,
        ),
      );
    }

    _particleCtrl.addListener(() {
      final dt = 0.016; // ~60fps tick
      for (final p in _particles) {
        p.y -= p.speed * dt;
        if (p.y < -0.05) {
          p.y = 1.1 + _rnd.nextDouble() * 0.2;
          p.x = _rnd.nextDouble();
          p.opacity = 0;
        }
        // fade in / out
        if (p.y > 0.85)
          p.opacity = (1.0 - p.y) / 0.15;
        else if (p.y < 0.1)
          p.opacity = p.y / 0.1;
        else
          p.opacity = 0.45;
      }
      setState(() {});
    });

    // Password strength listener
    _passwordController.addListener(_calculatePasswordStrength);
  }

  void _calculatePasswordStrength() {
    String password = _passwordController.text;
    double strength = 0;
    if (password.length >= 8) strength += 0.2;
    if (password.length >= 12) strength += 0.1;
    if (RegExp(r'[A-Z]').hasMatch(password)) strength += 0.2;
    if (RegExp(r'[a-z]').hasMatch(password)) strength += 0.2;
    if (RegExp(r'[0-9]').hasMatch(password)) strength += 0.15;
    if (RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(password)) strength += 0.15;
    setState(() => _passwordStrength = strength.clamp(0.0, 1.0));
  }

  Color _getStrengthColor() {
    if (_passwordStrength < 0.3) return Colors.red;
    if (_passwordStrength < 0.6) return Colors.orange;
    if (_passwordStrength < 0.8) return Colors.yellow;
    return Colors.green;
  }

  String _getStrengthText() {
    if (_passwordStrength < 0.3) return 'Weak';
    if (_passwordStrength < 0.6) return 'Medium';
    if (_passwordStrength < 0.8) return 'Good';
    return 'Strong';
  }

  @override
  void dispose() {
    _panelCtrl.dispose();
    _formCtrl.dispose();
    _particleCtrl.dispose();
    _cardCtrl.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _signinEmailController.dispose();
    _signinPasswordController.dispose();
    super.dispose();
  }

  void _switchMode(bool toLogin) {
    if (toLogin) {
      _panelCtrl.forward();
      _formCtrl.forward();
    } else {
      _panelCtrl.reverse();
      _formCtrl.reverse();
    }
  }

  // ─── FIREBASE SIGNUP HANDLER ───
  Future<void> _handleSignup() async {
    if (!_signupFormKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      UserCredential userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      await FirebaseFirestore.instance.collection('users').doc(userCredential.user!.uid).set({
        'uid': userCredential.user!.uid,
        'name': _nameController.text.trim(),
        'email': _emailController.text.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        _showSnack('Account created successfully! 🎉');
        await Future.delayed(const Duration(milliseconds: 1500));
      }
    } on FirebaseAuthException catch (e) {
      String message = 'An error occurred';
      if (e.code == 'weak-password') {
        message = 'The password is too weak';
      } else if (e.code == 'email-already-in-use') {
        message = 'An account already exists with this email';
      } else if (e.code == 'invalid-email') {
        message = 'Invalid email address';
      } else {
        message = 'Failed to create account: ${e.message}';
      }
      _showSnack(message);
    } catch (e) {
      _showSnack('Failed to create account. Please try again.');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // ─── FIREBASE SIGNIN HANDLER ───
  Future<void> _handleSignin() async {
    if (!_signinFormKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _signinEmailController.text.trim(),
        password: _signinPasswordController.text.trim(),
      );

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const HomePage(),
          ),
        );
      }
    } on FirebaseAuthException catch (e) {
      String message = 'An error occurred';
      if (e.code == 'user-not-found') {
        message = 'No account found with this email';
      } else if (e.code == 'wrong-password') {
        message = 'Incorrect password';
      } else if (e.code == 'invalid-email') {
        message = 'Invalid email address';
      } else if (e.code == 'user-disabled') {
        message = 'This account has been disabled';
      } else if (e.code == 'invalid-credential') {
        message = 'Invalid email or password';
      } else {
        message = 'Failed to sign in: ${e.message}';
      }
      _showSnack(message);
    } catch (e) {
      _showSnack('Failed to sign in. Please try again.');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          msg,
          style: const TextStyle(
            color: Color(0xFF1CFFD4),
            fontSize: 13.5,
            letterSpacing: 0.5,
          ),
        ),
        backgroundColor: const Color(0xFF111820),
        duration: const Duration(milliseconds: 1400),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: Color(0xFF1CFFD4), width: 1.5),
        ),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      ),
    );
  }

  // ─── BUILD ───
  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;

    return Scaffold(
      body: Stack(
        children: [
          // ── Background
          Container(color: const Color(0xFF0A0E13)),

          // ── Particles
          Positioned.fill(
            child: CustomPaint(painter: ParticlePainter(_particles)),
          ),

          // ── Centered Card (with entrance animation)
          Center(
            child: AnimatedBuilder(
              animation: _cardCtrl,
              builder: (ctx, child) {
                final t = _cardCtrl.value;
                final eased = 1.0 - math.pow(1.0 - t, 3); // ease-out cubic
                return Opacity(
                  opacity: eased,
                  child: Transform.translate(
                    offset: Offset(0, 40 * (1.0 - eased)),
                    child: Transform.scale(
                      scale: 0.93 + 0.07 * eased,
                      child: child,
                    ),
                  ),
                );
              },
              child: _buildCard(screenW),
            ),
          ),
        ],
      ),
    );
  }

  // ─── THE MAIN CARD ───
  Widget _buildCard(double screenW) {
    // Responsive sizing
    final cardW = math.min(screenW - 32, 720.0);
    final cardH = cardW * 0.58;

    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: cardW,
        height: cardH,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFF1CFFD4), width: 2),
          boxShadow: [
            BoxShadow(
              color: const Color(0x501CFFD4),
              blurRadius: 18,
              spreadRadius: 2,
            ),
            BoxShadow(
              color: const Color(0x201CFFD4),
              blurRadius: 40,
              spreadRadius: 6,
            ),
          ],
          color: const Color(0xFF111820),
        ),
        child: Stack(
          children: [
            // ── Teal diagonal panel (animated)
            _buildTealPanel(cardW, cardH),

            // ── Welcome text (animated)
            _buildWelcomeTexts(cardW, cardH),

            // ── Register Form
            _buildRegisterForm(cardW, cardH),

            // ── Login Form
            _buildLoginForm(cardW, cardH),
          ],
        ),
      ),
    );
  }

  // ─── TEAL DIAGONAL PANEL ───
  Widget _buildTealPanel(double cardW, double cardH) {
    return AnimatedBuilder(
      animation: _panelAnim,
      builder: (ctx, child) {
        // t=0 → Register (panel left), t=1 → Login (panel right)
        final t = _panelAnim.value;
        return ClipPath(
          clipper: _DiagonalClipper(progress: t),
          child: Container(
            width: cardW,
            height: cardH,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                transform: GradientRotation(160 * math.pi / 180),
                colors: const [
                  Color(0xFF145D57),
                  Color(0xFF1A8A7D),
                  Color(0xFF1CFFD4),
                ],
                stops: const [0.0, 0.5, 1.0],
              ),
            ),
          ),
        );
      },
    );
  }

  // ─── WELCOME TEXTS ───
  Widget _buildWelcomeTexts(double cardW, double cardH) {
    return AnimatedBuilder(
      animation: _panelAnim,
      builder: (ctx, child) {
        final t = _panelAnim.value;
        return Stack(
          children: [
            // WELCOME! (Register) — centred inside left panel
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              width: cardW * 0.43,
              child: Opacity(
                opacity: 1.0 - t,
                child: Transform.translate(
                  offset: Offset(-t * 50, 0),
                  child: const Align(
                    alignment: Alignment.center,
                    child: Text(
                      'WELCOME!',
                      style: TextStyle(
                        fontFamily: 'Rajdhani',
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: 2,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // WELCOME BACK! (Login) — centred inside right panel
            Positioned(
              right: 0,
              top: 0,
              bottom: 0,
              width: cardW * 0.43,
              child: Opacity(
                opacity: t,
                child: Transform.translate(
                  offset: Offset((1.0 - t) * 50, 0),
                  child: const Align(
                    alignment: Alignment.center,
                    child: Text(
                      'WELCOME\nBACK!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Rajdhani',
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: 2,
                        height: 1.2,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // ─── REGISTER FORM ───
  Widget _buildRegisterForm(double cardW, double cardH) {
    return AnimatedBuilder(
      animation: _formAnim,
      builder: (ctx, child) {
        final t = _formAnim.value; // 0 = visible, 1 = hidden
        return Positioned(
          right: 0,
          top: 0,
          bottom: 0,
          width: cardW * 0.50,
          child: Opacity(
            opacity: 1.0 - t,
            child: IgnorePointer(
              ignoring: t > 0.3,
              child: Transform.translate(
                offset: Offset(t * 60, 0),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: cardH * 0.12,
                  ),
                  child: Form(
                    key: _signupFormKey,
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          const Text(
                            'Register',
                            style: TextStyle(
                              fontFamily: 'Rajdhani',
                              fontSize: 22,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFFE8EDF2),
                              letterSpacing: 1,
                            ),
                          ),
                          const SizedBox(height: 18),
                          _inputField(
                            'Username',
                            Icons.person_outline,
                            _nameController,
                            validator: (v) => v == null || v.isEmpty
                                ? 'Please enter your name'
                                : (v.length < 2 ? 'Name must be at least 2 characters' : null),
                          ),
                          const SizedBox(height: 14),
                          _inputField(
                            'Email',
                            Icons.email_outlined,
                            _emailController,
                            isEmail: true,
                            validator: (v) => v == null || v.isEmpty
                                ? 'Please enter your email'
                                : (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(v)
                                    ? 'Please enter a valid email'
                                    : null),
                          ),
                          const SizedBox(height: 14),
                          _inputField(
                            'Password',
                            Icons.lock_outline,
                            _passwordController,
                            isPassword: true,
                            obscureText: _obscurePasswordSignup,
                            onToggle: () => setState(() => _obscurePasswordSignup = !_obscurePasswordSignup),
                            validator: (v) => v == null || v.isEmpty
                                ? 'Please enter a password'
                                : (v.length < 8 ? 'Password must be at least 8 characters' : null),
                          ),
                          if (_passwordController.text.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            _buildStrengthIndicator(),
                          ],
                          const SizedBox(height: 14),
                          _inputField(
                            'Confirm Password',
                            Icons.lock_outline,
                            _confirmPasswordController,
                            isPassword: true,
                            obscureText: _obscureConfirmPasswordSignup,
                            onToggle: () => setState(() => _obscureConfirmPasswordSignup = !_obscureConfirmPasswordSignup),
                            validator: (v) => v == null || v.isEmpty
                                ? 'Please confirm your password'
                                : (v != _passwordController.text ? 'Passwords do not match' : null),
                          ),
                          const SizedBox(height: 16),
                          _submitButton('REGISTER', _isLoading ? null : _handleSignup),
                          const SizedBox(height: 14),
                          _switchText(
                            'Already have an account?',
                            'Sign In',
                            () => _switchMode(true),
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

  // ─── LOGIN FORM ───
  Widget _buildLoginForm(double cardW, double cardH) {
    return AnimatedBuilder(
      animation: _formAnim,
      builder: (ctx, child) {
        final t = _formAnim.value; // 0 = hidden, 1 = visible
        return Positioned(
          left: 0,
          top: 0,
          bottom: 0,
          width: cardW * 0.50,
          child: Opacity(
            opacity: t,
            child: IgnorePointer(
              ignoring: t < 0.3,
              child: Transform.translate(
                offset: Offset((1.0 - t) * -60, 0),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 28,
                    vertical: cardH * 0.12,
                  ),
                  child: Form(
                    key: _signinFormKey,
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          const Text(
                            'Login',
                            style: TextStyle(
                              fontFamily: 'Rajdhani',
                              fontSize: 22,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFFE8EDF2),
                              letterSpacing: 1,
                            ),
                          ),
                          const SizedBox(height: 22),
                          _inputField(
                            'Enter your email',
                            Icons.person_outline,
                            _signinEmailController,
                            isEmail: true,
                            validator: (v) => v == null || v.isEmpty
                                ? 'Please enter your email'
                                : (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(v)
                                    ? 'Please enter a valid email'
                                    : null),
                          ),
                          const SizedBox(height: 14),
                          _inputField(
                            'Password',
                            Icons.lock_outline,
                            _signinPasswordController,
                            isPassword: true,
                            obscureText: _obscurePasswordSignin,
                            onToggle: () => setState(() => _obscurePasswordSignin = !_obscurePasswordSignin),
                            validator: (v) => v == null || v.isEmpty ? 'Please enter your password' : null,
                          ),
                          const SizedBox(height: 20),
                          _submitButton('LOGIN', _isLoading ? null : _handleSignin),
                          const SizedBox(height: 14),
                          _switchText(
                            "Don't have an account?",
                            'Sign Up',
                            () => _switchMode(false),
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

  // ─── SHARED INPUT FIELD ───
  Widget _inputField(
    String label,
    IconData icon,
    TextEditingController ctrl, {
    bool isPassword = false,
    bool isEmail = false,
    bool obscureText = false,
    VoidCallback? onToggle,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: const TextStyle(
            fontSize: 10.5,
            color: Color(0xFF7A8A9A),
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: ctrl,
                obscureText: isPassword && obscureText,
                keyboardType: isEmail ? TextInputType.emailAddress : TextInputType.text,
                validator: validator,
                style: const TextStyle(
                  color: Color(0xFFCDD5DE),
                  fontSize: 14,
                  fontFamily: 'Exo2',
                ),
                decoration: InputDecoration(
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 8,
                    horizontal: 4,
                  ),
                  border: const UnderlineInputBorder(
                    borderSide: BorderSide(
                      color: Color(0xFF2A3A4A),
                      width: 1.5,
                    ),
                  ),
                  enabledBorder: const UnderlineInputBorder(
                    borderSide: BorderSide(
                      color: Color(0xFF2A3A4A),
                      width: 1.5,
                    ),
                  ),
                  focusedBorder: const UnderlineInputBorder(
                    borderSide: BorderSide(
                      color: Color(0xFF1CFFD4),
                      width: 1.8,
                    ),
                  ),
                  errorBorder: const UnderlineInputBorder(
                    borderSide: BorderSide(
                      color: Colors.red,
                      width: 1.5,
                    ),
                  ),
                  focusedErrorBorder: const UnderlineInputBorder(
                    borderSide: BorderSide(
                      color: Colors.red,
                      width: 1.8,
                    ),
                  ),
                  hintText: 'Enter ${label.toLowerCase()}',
                  hintStyle: const TextStyle(
                    color: Color(0xFF3D4F60),
                    fontSize: 13,
                  ),
                  suffixIcon: isPassword
                      ? IconButton(
                          icon: Icon(
                            obscureText ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                            color: const Color(0xFF3D5A6E),
                            size: 18,
                          ),
                          onPressed: onToggle,
                        )
                      : null,
                ),
              ),
            ),
            if (!isPassword) ...[
              const SizedBox(width: 6),
              Icon(icon, color: const Color(0xFF3D5A6E), size: 18),
            ],
          ],
        ),
      ],
    );
  }

  // ─── SUBMIT BUTTON ───
  Widget _submitButton(String label, VoidCallback? onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 38,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: onTap == null
              ? const LinearGradient(
                  colors: [Color(0xFF555555), Color(0xFF888888), Color(0xFF555555)],
                  stops: [0.0, 0.5, 1.0],
                )
              : const LinearGradient(
                  colors: [Color(0xFF0E8A7A), Color(0xFF1CFFD4), Color(0xFF0E8A7A)],
                  stops: [0.0, 0.5, 1.0],
                ),
          boxShadow: onTap == null
              ? []
              : [
                  BoxShadow(
                    color: const Color(0x501CFFD4),
                    blurRadius: 10,
                    spreadRadius: 1,
                  ),
                ],
        ),
        child: Center(
          child: _isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    color: Color(0xFF0A1518),
                    strokeWidth: 2.5,
                  ),
                )
              : Text(
                  label,
                  style: const TextStyle(
                    fontFamily: 'Rajdhani',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF0A1518),
                    letterSpacing: 1.8,
                  ),
                ),
        ),
      ),
    );
  }

  // ─── SWITCH TEXT ("Already have an account? Sign In")
  Widget _switchText(String prefix, String linkText, VoidCallback onTap) {
    return Center(
      child: RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: '$prefix ',
              style: const TextStyle(color: Color(0xFF6A7D8E), fontSize: 11),
            ),
            WidgetSpan(
              child: GestureDetector(
                onTap: onTap,
                child: Text(
                  linkText,
                  style: const TextStyle(
                    color: Color(0xFF1CFFD4),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── PASSWORD STRENGTH INDICATOR ───
  Widget _buildStrengthIndicator() {
    return Row(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: _passwordStrength,
              backgroundColor: const Color(0xFF2A3A4A),
              valueColor: AlwaysStoppedAnimation(_getStrengthColor()),
              minHeight: 6,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: _getStrengthColor().withOpacity(0.2),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: _getStrengthColor().withOpacity(0.5), width: 1),
          ),
          child: Text(
            _getStrengthText(),
            style: TextStyle(
              color: _getStrengthColor(),
              fontWeight: FontWeight.bold,
              fontSize: 10,
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
// DIAGONAL CLIP PATH
// ─────────────────────────────────────────────
// progress 0 → panel on LEFT  (Register)
// progress 1 → panel on RIGHT (Login)
class _DiagonalClipper extends CustomClipper<Path> {
  final double progress;
  _DiagonalClipper({required this.progress});

  @override
  Path getClip(Size size) {
    final w = size.width;
    final h = size.height;
    final path = Path();

    // Register (t=0): left trapezoid  → (0,0) (0.48w,0) (0.38w,h) (0,h)
    // Login    (t=1): right trapezoid → (0.52w,0) (w,0) (w,h) (0.62w,h)

    final topLeft = w * 0.0 * (1 - progress) + w * 0.52 * progress;
    final topRight = w * 0.48 * (1 - progress) + w * 1.0 * progress;
    final botRight = w * 0.38 * (1 - progress) + w * 1.0 * progress;
    final botLeft = w * 0.0 * (1 - progress) + w * 0.62 * progress;

    path.moveTo(topLeft, 0);
    path.lineTo(topRight, 0);
    path.lineTo(botRight, h);
    path.lineTo(botLeft, h);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant _DiagonalClipper oldClipper) =>
      oldClipper.progress != progress;
}