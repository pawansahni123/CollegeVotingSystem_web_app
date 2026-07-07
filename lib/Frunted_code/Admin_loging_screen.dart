import 'package:college_voting_system/All_contener/Admin_Dashboard.dart';
import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'dart:ui';
// import 'admin_dashboard.dart';

// ★ Admin password — sirf yahan change karna hai
const String _kAdminPassword = 'admin@123';

// ============================================================
// ADMIN LOGIN SCREEN
// ============================================================
class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({Key? key}) : super(key: key);

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen>
    with TickerProviderStateMixin {
  final TextEditingController _passwordController = TextEditingController();
  bool _isPasswordVisible = false;
  bool _isWrong = false;
  bool _isLoading = false;
  String _errorMessage = '';

  late AnimationController _bgController;
  late AnimationController _cardController;
  late AnimationController _shakeController;
  late AnimationController _pulseController;

  late Animation<double> _cardFade;
  late Animation<Offset> _cardSlide;
  late Animation<double> _cardScale;
  late Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();

    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();

    _cardController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);

    _cardFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _cardController,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
      ),
    );
    _cardSlide = Tween<Offset>(begin: const Offset(0, 0.25), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _cardController,
            curve: const Interval(0.1, 0.8, curve: Curves.easeOutCubic),
          ),
        );
    _cardScale = Tween<double>(begin: 0.88, end: 1.0).animate(
      CurvedAnimation(
        parent: _cardController,
        curve: const Interval(0.2, 1.0, curve: Curves.easeOut),
      ),
    );
    _pulseAnim = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _cardController.forward();
  }

  @override
  void dispose() {
    _bgController.dispose();
    _cardController.dispose();
    _shakeController.dispose();
    _pulseController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _verifyPassword() async {
    final entered = _passwordController.text;
    if (entered.isEmpty) {
      _triggerError('Password daalna zaroori hai.');
      return;
    }
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;

    if (entered == _kAdminPassword) {
      setState(() => _isLoading = false);
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => const AdminDashboard(),
          transitionsBuilder: (_, anim, __, child) =>
              FadeTransition(opacity: anim, child: child),
          transitionDuration: const Duration(milliseconds: 500),
        ),
      );
    } else {
      setState(() => _isLoading = false);
      _triggerError('Galat password! Dobara try karein.');
    }
  }

  void _triggerError(String msg) {
    setState(() {
      _isWrong = true;
      _errorMessage = msg;
    });
    _shakeController.forward(from: 0).then((_) => _shakeController.reverse());
    _passwordController.clear();
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted)
        setState(() {
          _isWrong = false;
          _errorMessage = '';
        });
    });
  }

  // ── Animated background (deep dark red-purple for admin)
  Widget _buildBackground() {
    return AnimatedBuilder(
      animation: _bgController,
      builder: (_, __) {
        final t = _bgController.value;
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color.lerp(
                  const Color(0xFF0D0621),
                  const Color(0xFF1A0A2E),
                  (t * 2) % 1,
                )!,
                Color.lerp(
                  const Color(0xFF1A0A2E),
                  const Color(0xFF2D0B4E),
                  (t * 2) % 1,
                )!,
                Color.lerp(
                  const Color(0xFF2D0B4E),
                  const Color(0xFF0D0621),
                  (t * 2) % 1,
                )!,
              ],
            ),
          ),
          child: Stack(
            children: [
              _blob(const Color(0xFF7B2FBE), 300, 0.12, -80, -80, t, 0.0),
              _blob(const Color(0xFFE040FB), 220, 0.08, null, -60, t, 0.4),
              _blob(const Color(0xFF3D5AFE), 260, 0.10, -100, null, t, 0.7),
              // Grid lines overlay
              Positioned.fill(child: CustomPaint(painter: _GridPainter())),
            ],
          ),
        );
      },
    );
  }

  Widget _blob(
    Color color,
    double size,
    double opacity,
    double? top,
    double? left,
    double t,
    double phase,
  ) {
    final v = (t + phase) % 1.0;
    return Positioned(
      top: top,
      left: left,
      bottom: top == null ? -80 : null,
      right: left == null ? -60 : null,
      child: Transform.translate(
        offset: Offset(
          math.sin(v * 2 * math.pi) * 25,
          math.cos(v * 2 * math.pi) * 25,
        ),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color.withOpacity(opacity),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(opacity * 2),
                blurRadius: 80,
                spreadRadius: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          _buildBackground(),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: FadeTransition(
                  opacity: _cardFade,
                  child: SlideTransition(
                    position: _cardSlide,
                    child: ScaleTransition(
                      scale: _cardScale,
                      child: Container(
                        constraints: const BoxConstraints(maxWidth: 400),
                        child: _buildCard(),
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

  Widget _buildCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: const EdgeInsets.all(36),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.07),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: const Color(0xFFAB47BC).withOpacity(0.35),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF7B2FBE).withOpacity(0.25),
                blurRadius: 40,
                spreadRadius: 5,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ── Shield Icon with pulse
              AnimatedBuilder(
                animation: _pulseAnim,
                builder: (_, child) =>
                    Transform.scale(scale: _pulseAnim.value, child: child),
                child: Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [Color(0xFF7B2FBE), Color(0xFFE040FB)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFAB47BC).withOpacity(0.5),
                        blurRadius: 25,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.admin_panel_settings_rounded,
                    color: Colors.white,
                    size: 48,
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // ── Title
              const Text(
                'Admin Access',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'College Voting System',
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.purple.shade200,
                  letterSpacing: 0.3,
                ),
              ),

              const SizedBox(height: 8),

              // ── Warning badge
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.red.withOpacity(0.4)),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.warning_amber_rounded,
                      color: Colors.redAccent,
                      size: 14,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'Sirf Authorized Admin ke liye',
                      style: TextStyle(
                        color: Colors.redAccent,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // ── Password field
              AnimatedBuilder(
                animation: _shakeController,
                builder: (_, child) => Transform.translate(
                  offset: Offset(
                    math.sin(_shakeController.value * 4 * math.pi) * 12,
                    0,
                  ),
                  child: child,
                ),
                child: Container(
                  decoration: BoxDecoration(
                    color: _isWrong
                        ? Colors.red.withOpacity(0.12)
                        : Colors.white.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: _isWrong
                          ? Colors.red.shade400
                          : const Color(0xFFAB47BC).withOpacity(0.4),
                      width: 1.5,
                    ),
                  ),
                  child: TextFormField(
                    controller: _passwordController,
                    obscureText: !_isPasswordVisible,
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                    onFieldSubmitted: (_) => _verifyPassword(),
                    decoration: InputDecoration(
                      hintText: 'Admin Password',
                      hintStyle: TextStyle(
                        color: _isWrong
                            ? Colors.red.shade300
                            : Colors.white.withOpacity(0.4),
                        fontSize: 15,
                      ),
                      prefixIcon: Icon(
                        Icons.key_rounded,
                        color: _isWrong
                            ? Colors.red.shade300
                            : Colors.purple.shade300,
                        size: 22,
                      ),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _isPasswordVisible
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          color: Colors.white.withOpacity(0.6),
                          size: 20,
                        ),
                        onPressed: () => setState(
                          () => _isPasswordVisible = !_isPasswordVisible,
                        ),
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 18,
                      ),
                    ),
                  ),
                ),
              ),

              // ── Error message
              AnimatedSize(
                duration: const Duration(milliseconds: 300),
                child: _isWrong
                    ? Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.error_outline,
                              color: Colors.redAccent,
                              size: 15,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              _errorMessage,
                              style: const TextStyle(
                                color: Colors.redAccent,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      )
                    : const SizedBox.shrink(),
              ),

              const SizedBox(height: 28),

              // ── Login Button
              GestureDetector(
                onTap: _isLoading ? null : _verifyPassword,
                child: Container(
                  width: double.infinity,
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: _isLoading
                        ? LinearGradient(
                            colors: [
                              Colors.grey.shade700,
                              Colors.grey.shade600,
                            ],
                          )
                        : const LinearGradient(
                            colors: [Color(0xFF7B2FBE), Color(0xFFE040FB)],
                          ),
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF7B2FBE).withOpacity(0.45),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Center(
                    child: _isLoading
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2.5,
                            ),
                          )
                        : const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.lock_open_rounded,
                                color: Colors.white,
                                size: 20,
                              ),
                              SizedBox(width: 10),
                              Text(
                                'Admin Login',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // ── Back button
              TextButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 14),
                label: const Text('Back to Menu'),
                style: TextButton.styleFrom(
                  foregroundColor: Colors.white54,
                  textStyle: const TextStyle(fontSize: 13),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Subtle grid background painter
class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.03)
      ..strokeWidth = 1;
    const step = 40.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
