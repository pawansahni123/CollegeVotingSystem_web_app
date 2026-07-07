import 'package:flutter/material.dart';
import 'dart:math';
import 'dart:ui';
import 'package:cloud_firestore/cloud_firestore.dart';

// ★ Yahan apna password set karo — sirf yahi jagah change karna hai
const String _kAppPassword = 'admin@123'; // ← Apna password yahan likhein

// ============================================================
// LOCK SCREEN
// App khulne par sabse pehle yeh screen aayegi
// Sahi password daalne ke baad hi Election Result Screen
// pe jaane milega
// ============================================================
class LockScreen extends StatefulWidget {
  const LockScreen({Key? key}) : super(key: key);

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> with TickerProviderStateMixin {
  final TextEditingController _passwordController = TextEditingController();
  bool _isPasswordVisible = false;
  bool _isWrong = false;
  String _errorMessage = '';

  late AnimationController _fadeController;
  late AnimationController _slideController;
  late AnimationController _shakeController;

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

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _fadeController, curve: Curves.easeOut));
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
      // ★ Password sahi hai → Election Result Screen pe jaao
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) =>
              const ElectionResultWidget(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
          transitionDuration: const Duration(milliseconds: 600),
        ),
      );
    } else {
      // ★ Password galat hai → error shake animation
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

    // 3 second baad error message hatao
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
          // Animated gradient background
          const _LockGradientBackground(),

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
                      child: _GlassmorphicCard(
                        child: Padding(
                          padding: const EdgeInsets.all(36),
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
                                      Color(0xFF3B82F6),
                                      Color(0xFF4F46E5),
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(
                                        0xFF3B82F6,
                                      ).withOpacity(0.4),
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
                              Text(
                                'Secure Access',
                                style: TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  shadows: [
                                    Shadow(
                                      blurRadius: 10,
                                      color: Colors.black.withOpacity(0.3),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Election Result System',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.blue.shade100,
                                ),
                              ),

                              const SizedBox(height: 36),

                              // ── Password Field with shake animation ──
                              AnimatedBuilder(
                                animation: _shakeController,
                                builder: (context, child) {
                                  final sineValue = sin(
                                    _shakeController.value * 4 * pi,
                                  );
                                  return Transform.translate(
                                    offset: Offset(sineValue * 12, 0),
                                    child: child,
                                  );
                                },
                                child: TextFormField(
                                  controller: _passwordController,
                                  obscureText: !_isPasswordVisible,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                  ),
                                  onFieldSubmitted: (_) => _verifyPassword(),
                                  decoration: InputDecoration(
                                    labelText: 'Password Enter Karein',
                                    labelStyle: TextStyle(
                                      color: _isWrong
                                          ? Colors.red.shade300
                                          : Colors.white70,
                                    ),
                                    prefixIcon: Icon(
                                      Icons.key_rounded,
                                      color: _isWrong
                                          ? Colors.red.shade300
                                          : Colors.white70,
                                    ),
                                    suffixIcon: IconButton(
                                      icon: Icon(
                                        _isPasswordVisible
                                            ? Icons.visibility_off
                                            : Icons.visibility,
                                        color: Colors.white70,
                                      ),
                                      onPressed: () {
                                        setState(() {
                                          _isPasswordVisible =
                                              !_isPasswordVisible;
                                        });
                                      },
                                    ),
                                    filled: true,
                                    fillColor: _isWrong
                                        ? Colors.red.withOpacity(0.15)
                                        : Colors.white.withOpacity(0.1),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(16),
                                      borderSide: BorderSide(
                                        color: Colors.white.withOpacity(0.2),
                                        width: 2,
                                      ),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(16),
                                      borderSide: BorderSide(
                                        color: _isWrong
                                            ? Colors.red.shade400
                                            : Colors.white.withOpacity(0.2),
                                        width: 2,
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(16),
                                      borderSide: BorderSide(
                                        color: _isWrong
                                            ? Colors.red.shade400
                                            : Colors.blue.shade300,
                                        width: 2,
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
                                        padding: const EdgeInsets.only(top: 10),
                                        child: Row(
                                          children: [
                                            const Icon(
                                              Icons.error_outline,
                                              color: Colors.redAccent,
                                              size: 16,
                                            ),
                                            const SizedBox(width: 6),
                                            Text(
                                              _errorMessage,
                                              style: const TextStyle(
                                                color: Colors.redAccent,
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
                                  height: 58,
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [
                                        Color(0xFF3B82F6),
                                        Color(0xFF4F46E5),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(16),
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(
                                          0xFF3B82F6,
                                        ).withOpacity(0.5),
                                        blurRadius: 20,
                                        offset: const Offset(0, 8),
                                      ),
                                    ],
                                  ),
                                  child: const Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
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
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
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
}

// ============================================================
// Lock Screen ke liye Gradient Background
// (Election Result ki color scheme use ki hai — blue/indigo)
// ============================================================
class _LockGradientBackground extends StatefulWidget {
  const _LockGradientBackground({Key? key}) : super(key: key);

  @override
  State<_LockGradientBackground> createState() =>
      _LockGradientBackgroundState();
}

class _LockGradientBackgroundState extends State<_LockGradientBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 6),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color.lerp(
                  const Color(0xFF3B82F6),
                  const Color(0xFF4F46E5),
                  (_controller.value * 2) % 1,
                )!,
                Color.lerp(
                  const Color(0xFF4F46E5),
                  const Color(0xFF7C3AED),
                  (_controller.value * 2) % 1,
                )!,
                Color.lerp(
                  const Color(0xFF7C3AED),
                  const Color(0xFF3B82F6),
                  (_controller.value * 2) % 1,
                )!,
              ],
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                top: 50,
                left: 50,
                child: _FloatingBlob(
                  controller: _controller,
                  color: Colors.pink.shade300.withOpacity(0.3),
                  size: 300,
                  offset: 0,
                ),
              ),
              Positioned(
                top: 100,
                right: 50,
                child: _FloatingBlob(
                  controller: _controller,
                  color: Colors.yellow.shade300.withOpacity(0.3),
                  size: 250,
                  offset: 0.33,
                ),
              ),
              Positioned(
                bottom: 100,
                left: 100,
                child: _FloatingBlob(
                  controller: _controller,
                  color: Colors.blue.shade300.withOpacity(0.3),
                  size: 280,
                  offset: 0.66,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _FloatingBlob extends StatelessWidget {
  final AnimationController controller;
  final Color color;
  final double size;
  final double offset;

  const _FloatingBlob({
    Key? key,
    required this.controller,
    required this.color,
    required this.size,
    required this.offset,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        final value = (controller.value + offset) % 1;
        return Transform.translate(
          offset: Offset(sin(value * 2 * pi) * 30, cos(value * 2 * pi) * 30),
          child: Transform.scale(
            scale: 0.9 + (sin(value * 2 * pi) * 0.1),
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color,
                boxShadow: [
                  BoxShadow(
                    color: color.withOpacity(0.5),
                    blurRadius: 100,
                    spreadRadius: 20,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

// ============================================================
// Lock Screen ke liye Glassmorphic Card
// ============================================================
class _GlassmorphicCard extends StatelessWidget {
  final Widget child;

  const _GlassmorphicCard({Key? key, required this.child}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withOpacity(0.1),
            Colors.white.withOpacity(0.05),
          ],
        ),
        border: Border.all(color: Colors.white.withOpacity(0.2), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 40,
            spreadRadius: 5,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: child,
        ),
      ),
    );
  }
}

// ============================================================
// Main Election Result Widget
// (Koi bhi change nahi kiya — bilkul original)
// ============================================================
class ElectionResultWidget extends StatefulWidget {
  const ElectionResultWidget({Key? key}) : super(key: key);

  @override
  State<ElectionResultWidget> createState() => _ElectionResultWidgetState();
}

class _ElectionResultWidgetState extends State<ElectionResultWidget>
    with TickerProviderStateMixin {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String selectedSemester = 'All';
  final TextEditingController searchController = TextEditingController();
  late AnimationController _searchBarController;
  late AnimationController _cardsController;
  late Animation<double> _searchBarAnimation;
  late Animation<double> _fadeAnimation;

  bool _isVotingEnded = false;
  bool _isLoadingVotingStatus = true;

  final List<String> semesters = ['All', '1', '2', '3', '4', '5', '6'];

  final List<DepartmentModel> departments = [
    DepartmentModel(
      name: 'Computer Science & Engineering',
      icon: '💻',
      colorStart: const Color(0xFF3B82F6),
      colorEnd: const Color(0xFF4F46E5),
    ),
    DepartmentModel(
      name: 'Electronics Engineering',
      icon: '⚡',
      colorStart: const Color(0xFF8B5CF6),
      colorEnd: const Color(0xFFEC4899),
    ),
    DepartmentModel(
      name: 'Civil Engineering',
      icon: '🏗️',
      colorStart: const Color(0xFFF97316),
      colorEnd: const Color(0xFFEF4444),
    ),
    DepartmentModel(
      name: 'Mechanical Engineering',
      icon: '⚙️',
      colorStart: const Color(0xFF10B981),
      colorEnd: const Color(0xFF14B8A6),
    ),
    DepartmentModel(
      name: 'Electrical Engineering',
      icon: '🔌',
      colorStart: const Color(0xFFFBBF24),
      colorEnd: const Color(0xFFF97316),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _searchBarController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _cardsController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _searchBarAnimation = CurvedAnimation(
      parent: _searchBarController,
      curve: Curves.easeOutBack,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _cardsController,
      curve: Curves.easeOut,
    );

    _searchBarController.forward();
    _cardsController.forward();
    _checkVotingStatus();
  }

  @override
  void dispose() {
    _searchBarController.dispose();
    _cardsController.dispose();
    searchController.dispose();
    super.dispose();
  }

  // BACKEND: Check if voting has ended
  Future<void> _checkVotingStatus() async {
    try {
      final configDoc = await _firestore
          .collection('votingConfig')
          .doc('settings')
          .get();

      if (configDoc.exists) {
        final data = configDoc.data()!;
        final votingEndTime = (data['votingEndTime'] as Timestamp?)?.toDate();

        if (votingEndTime != null) {
          final now = DateTime.now();
          setState(() {
            _isVotingEnded = now.isAfter(votingEndTime);
            _isLoadingVotingStatus = false;
          });
        } else {
          setState(() {
            _isVotingEnded = true;
            _isLoadingVotingStatus = false;
          });
        }
      } else {
        setState(() {
          _isVotingEnded = true;
          _isLoadingVotingStatus = false;
        });
      }
    } catch (e) {
      print('Error checking voting status: $e');
      setState(() {
        _isVotingEnded = true;
        _isLoadingVotingStatus = false;
      });
    }
  }

  // BACKEND: Fetch top candidate for department and semester
  Future<Map<String, dynamic>?> getTopCandidate(
    String department,
    String semester,
  ) async {
    try {
      Query query = _firestore
          .collection('candidates')
          .where('branch', isEqualTo: department);

      if (semester != 'All') {
        query = query.where('semester', isEqualTo: semester);
      }

      final snapshot = await query.get();

      if (snapshot.docs.isEmpty) {
        return null;
      }

      DocumentSnapshot? topCandidate;
      int maxVotes = -1;

      for (var doc in snapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        final votes = data['votes'] ?? 0;

        if (votes > maxVotes) {
          maxVotes = votes;
          topCandidate = doc;
        }
      }

      if (topCandidate == null) {
        return null;
      }

      final data = topCandidate.data() as Map<String, dynamic>;
      return {
        'name': data['fullName'] ?? 'Unknown',
        'votes': data['votes'] ?? 0,
      };
    } catch (e) {
      print('Error fetching top candidate: $e');
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF0F9FF), Color(0xFFFFFFFF)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildSearchBar(),
              const SizedBox(height: 16),

              // Voting status banner
              if (_isLoadingVotingStatus)
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: LinearProgressIndicator(),
                )
              else if (!_isVotingEnded)
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.blue),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Voting in progress - Current results shown',
                          style: TextStyle(
                            color: Colors.blue,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              else
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.green.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.check_circle, color: Colors.green),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Voting ended - Final results',
                          style: TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 16),
              _buildSemesterChips(),
              const SizedBox(height: 20),
              Expanded(child: _buildDepartmentCards()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(0, -1),
        end: Offset.zero,
      ).animate(_searchBarAnimation),
      child: FadeTransition(
        opacity: _searchBarAnimation,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF3B82F6), Color(0xFF4F46E5)],
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.blue.withOpacity(0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: TextField(
              controller: searchController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Search Candidate Name...',
                hintStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
                prefixIcon: const Icon(Icons.search, color: Colors.white),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () {
                    searchController.clear();
                  },
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSemesterChips() {
    return SizedBox(
      height: 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: semesters.length,
        itemBuilder: (context, index) {
          final semester = semesters[index];
          final isSelected = semester == selectedSemester;
          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: _buildSemesterChip(semester, isSelected),
          );
        },
      ),
    );
  }

  Widget _buildSemesterChip(String semester, bool isSelected) {
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedSemester = semester;
        });
      },
      child: AnimatedScale(
        scale: isSelected ? 1.05 : 0.95,
        duration: const Duration(milliseconds: 200),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          decoration: BoxDecoration(
            gradient: isSelected
                ? const LinearGradient(
                    colors: [Color(0xFF3B82F6), Color(0xFF4F46E5)],
                  )
                : null,
            color: isSelected ? null : Colors.grey[200],
            borderRadius: BorderRadius.circular(25),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: Colors.blue.withOpacity(0.4),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : [],
          ),
          child: Text(
            semester == 'All' ? semester : 'Sem $semester',
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.grey[800],
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDepartmentCards() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: departments.length,
        itemBuilder: (context, index) {
          return TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: 1.0),
            duration: Duration(milliseconds: 400 + (index * 150)),
            curve: Curves.easeOutBack,
            builder: (context, value, child) {
              return Transform.translate(
                offset: Offset(0, 50 * (1 - value)),
                child: Opacity(opacity: value, child: child),
              );
            },
            child: _buildDepartmentCard(departments[index], index),
          );
        },
      ),
    );
  }

  Widget _buildDepartmentCard(DepartmentModel department, int index) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: FutureBuilder<Map<String, dynamic>?>(
        future: getTopCandidate(department.name, selectedSemester),
        builder: (context, snapshot) {
          final topCandidate = snapshot.data;

          return Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => DepartmentDetailScreen(
                      department: department,
                      semester: selectedSemester,
                      isVotingEnded: _isVotingEnded,
                    ),
                  ),
                );
              },
              borderRadius: BorderRadius.circular(20),
              child: Ink(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [department.colorStart, department.colorEnd],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: department.colorStart.withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Center(
                          child: Text(
                            department.icon,
                            style: const TextStyle(fontSize: 30),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              department.name,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            if (snapshot.connectionState ==
                                ConnectionState.waiting)
                              Text(
                                'Loading...',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.9),
                                  fontSize: 13,
                                ),
                              )
                            else if (topCandidate != null)
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _isVotingEnded
                                        ? 'Winner: ${topCandidate['name']}'
                                        : 'Leading: ${topCandidate['name']}',
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.95),
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Votes: ${topCandidate['votes']}',
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.9),
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              )
                            else
                              Text(
                                'No candidates registered',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.9),
                                  fontSize: 13,
                                ),
                              ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.arrow_forward_ios,
                        color: Colors.white,
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ============================================
// DEPARTMENT MODEL
// ============================================
class DepartmentModel {
  final String name;
  final String icon;
  final Color colorStart;
  final Color colorEnd;

  const DepartmentModel({
    required this.name,
    required this.icon,
    required this.colorStart,
    required this.colorEnd,
  });
}

// ============================================
// DEPARTMENT DETAIL SCREEN (RESULTS)
// ============================================
class DepartmentDetailScreen extends StatefulWidget {
  final DepartmentModel department;
  final String semester;
  final bool isVotingEnded;

  const DepartmentDetailScreen({
    Key? key,
    required this.department,
    required this.semester,
    required this.isVotingEnded,
  }) : super(key: key);

  @override
  State<DepartmentDetailScreen> createState() => _DepartmentDetailScreenState();
}

class _DepartmentDetailScreenState extends State<DepartmentDetailScreen>
    with TickerProviderStateMixin {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<CandidateModel> candidates = [];
  late AnimationController _listController;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _listController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _loadCandidates();
  }

  @override
  void dispose() {
    _listController.dispose();
    super.dispose();
  }

  // BACKEND: Load candidates from Firestore
  Future<void> _loadCandidates() async {
    try {
      Query query = _firestore
          .collection('candidates')
          .where('branch', isEqualTo: widget.department.name);

      if (widget.semester != 'All') {
        query = query.where('semester', isEqualTo: widget.semester);
      }

      final snapshot = await query.get();

      if (snapshot.docs.isEmpty) {
        setState(() {
          candidates = [];
          _isLoading = false;
        });
        return;
      }

      List<CandidateModel> loadedCandidates = [];
      for (var doc in snapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        loadedCandidates.add(
          CandidateModel(
            name: data['fullName'] ?? 'Unknown',
            votes: data['votes'] ?? 0,
            avatar: _getAvatar(data['fullName'] ?? ''),
            percentage: 0.0,
            isWinner: false,
            semester: data['semester'] ?? '',
            branch: data['branch'] ?? '',
            candidateId: doc.id,
          ),
        );
      }

      final totalVotes = loadedCandidates.fold<int>(
        0,
        (sum, candidate) => sum + candidate.votes,
      );

      if (loadedCandidates.isNotEmpty && totalVotes > 0) {
        loadedCandidates.sort((a, b) => b.votes.compareTo(a.votes));
        final maxVotes = loadedCandidates.first.votes;

        for (var candidate in loadedCandidates) {
          candidate.percentage = ((candidate.votes / totalVotes) * 100);
          candidate.isWinner = candidate.votes == maxVotes && maxVotes > 0;
        }
      }

      setState(() {
        candidates = loadedCandidates;
        _isLoading = false;
      });

      _listController.forward();
    } catch (e) {
      print('Error loading candidates: $e');
      setState(() {
        candidates = [];
        _isLoading = false;
      });
    }
  }

  String _getAvatar(String name) {
    if (name.isEmpty) return '👤';
    return name[0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [widget.department.colorStart, widget.department.colorEnd],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              Expanded(
                child: Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                  ),
                  child: _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : _buildCandidatesList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                icon: const Icon(
                  Icons.arrow_back,
                  color: Colors.white,
                  size: 28,
                ),
                onPressed: () => Navigator.pop(context),
              ),
              const Spacer(),
            ],
          ),
          const SizedBox(height: 10),
          Text(widget.department.icon, style: const TextStyle(fontSize: 50)),
          const SizedBox(height: 12),
          Text(
            widget.department.name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              widget.semester == 'All'
                  ? 'All Semesters'
                  : 'Semester ${widget.semester}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Text(
              '${candidates.length} Candidates',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCandidatesList() {
    if (candidates.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.info_outline, size: 80, color: Colors.grey),
            const SizedBox(height: 16),
            const Text(
              'No candidates found',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'for ${widget.department.name}',
              style: const TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: candidates.length,
      itemBuilder: (context, index) {
        return SlideTransition(
          position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
              .animate(
                CurvedAnimation(
                  parent: _listController,
                  curve: Interval(index * 0.15, 1.0, curve: Curves.easeOut),
                ),
              ),
          child: _buildCandidateCard(candidates[index], index),
        );
      },
    );
  }

  Widget _buildCandidateCard(CandidateModel candidate, int index) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.15),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
          border: candidate.isWinner
              ? Border.all(color: Colors.amber.shade600, width: 2.5)
              : null,
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  Stack(
                    children: [
                      Container(
                        width: 65,
                        height: 65,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              widget.department.colorStart,
                              widget.department.colorEnd,
                            ],
                          ),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: widget.department.colorStart.withOpacity(
                                0.3,
                              ),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            candidate.avatar,
                            style: const TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      if (candidate.isWinner)
                        Positioned(
                          right: -2,
                          bottom: -2,
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Colors.amber.shade600,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                            child: const Icon(
                              Icons.emoji_events,
                              color: Colors.white,
                              size: 16,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                candidate.name,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.3,
                                ),
                              ),
                            ),
                            if (candidate.isWinner)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      Colors.amber.shade400,
                                      Colors.amber.shade600,
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.amber.withOpacity(0.3),
                                      blurRadius: 6,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: const Text(
                                  'WINNER',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Icon(
                              Icons.school,
                              size: 14,
                              color: Colors.grey[600],
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                'Sem ${candidate.semester} • ${candidate.branch}',
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 12,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.how_to_vote,
                                  size: 16,
                                  color: Colors.grey[600],
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Total Votes',
                                  style: TextStyle(
                                    color: Colors.grey[600],
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                            TweenAnimationBuilder<int>(
                              tween: IntTween(begin: 0, end: candidate.votes),
                              duration: const Duration(milliseconds: 1800),
                              curve: Curves.easeOutCubic,
                              builder: (context, value, child) {
                                return Text(
                                  '$value',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: widget.department.colorStart,
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: TweenAnimationBuilder<double>(
                            tween: Tween(
                              begin: 0.0,
                              end: candidate.percentage / 100,
                            ),
                            duration: const Duration(milliseconds: 1800),
                            curve: Curves.easeOutCubic,
                            builder: (context, value, child) {
                              return Stack(
                                children: [
                                  Container(
                                    height: 10,
                                    decoration: BoxDecoration(
                                      color: Colors.grey[200],
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  FractionallySizedBox(
                                    widthFactor: value,
                                    child: Container(
                                      height: 10,
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [
                                            widget.department.colorStart,
                                            widget.department.colorEnd,
                                          ],
                                        ),
                                        borderRadius: BorderRadius.circular(10),
                                        boxShadow: [
                                          BoxShadow(
                                            color: widget.department.colorStart
                                                .withOpacity(0.3),
                                            blurRadius: 4,
                                            offset: const Offset(0, 2),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 6),
                        TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0.0, end: candidate.percentage),
                          duration: const Duration(milliseconds: 1800),
                          curve: Curves.easeOutCubic,
                          builder: (context, value, child) {
                            return Text(
                              '${value.toStringAsFixed(1)}%',
                              style: TextStyle(
                                color: widget.department.colorStart,
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================
// CANDIDATE MODEL
// ============================================
class CandidateModel {
  final String name;
  final int votes;
  final String avatar;
  double percentage;
  bool isWinner;
  final String semester;
  final String branch;
  final String candidateId;

  CandidateModel({
    required this.name,
    required this.votes,
    required this.avatar,
    required this.percentage,
    required this.isWinner,
    required this.semester,
    required this.branch,
    required this.candidateId,
  });
}
