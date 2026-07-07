import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math' as math;
import 'dart:async';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(statusBarColor: Colors.transparent),
  );
  runApp(const MenPageApp());
}

class MenPageApp extends StatelessWidget {
  const MenPageApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'College Voting System',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'Roboto',
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1565C0)),
        useMaterial3: true,
      ),
      home: const IntroductionPage(),
    );
  }
}

// ─────────────────────────────────────────────────────────
// COLORS
// ─────────────────────────────────────────────────────────
class AppColors {
  static const navy = Color(0xFF0A1628);
  static const navyDeep = Color(0xFF040D1A);
  static const blue = Color(0xFF1565C0);
  static const accent = Color(0xFF2196F3);
  static const bright = Color(0xFF42A5F5);
  static const teal = Color(0xFF00BCD4);
  static const gold = Color(0xFFFFD54F);
  static const white = Color(0xFFFFFFFF);
  static const glass = Color(0x12FFFFFF);
  static const glassBorder = Color(0x1FFFFFFF);
  static const textMuted = Color(0x99FFFFFF);
}

// ─────────────────────────────────────────────────────────
// INTRODUCTION PAGE
// ─────────────────────────────────────────────────────────
class IntroductionPage extends StatefulWidget {
  const IntroductionPage({super.key});
  @override
  State<IntroductionPage> createState() => _IntroductionPageState();
}

class _IntroductionPageState extends State<IntroductionPage>
    with TickerProviderStateMixin {
  late AnimationController _orbCtrl;
  late AnimationController _heroCtrl;
  late AnimationController _floatCtrl;
  late AnimationController _liveCtrl;
  final ScrollController _scroll = ScrollController();

  // GlobalKeys for section scroll
  final _featuresKey = GlobalKey();
  final _howKey = GlobalKey();
  final _archKey = GlobalKey();
  final _securityKey = GlobalKey();

  void _scrollToSection(GlobalKey key) {
    final ctx = key.currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(
      ctx,
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeInOutCubic,
      alignment: 0.0,
    );
  }

  // Live vote simulation
  double _v1 = 0.48, _v2 = 0.35, _v3 = 0.17;
  int _totalVotes = 1248;
  Timer? _voteTimer;

  @override
  void initState() {
    super.initState();
    _orbCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat(reverse: true);
    _heroCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..forward();
    _floatCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
    _liveCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _voteTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      final r = math.Random();
      setState(() {
        _v1 = 0.46 + r.nextDouble() * 0.04;
        _v2 = 0.33 + r.nextDouble() * 0.04;
        _v3 = 1.0 - _v1 - _v2;
        _totalVotes = 1240 + r.nextInt(25);
      });
    });
  }

  @override
  void dispose() {
    _orbCtrl.dispose();
    _heroCtrl.dispose();
    _floatCtrl.dispose();
    _liveCtrl.dispose();
    _voteTimer?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final isMobile = w < 800;

    return Scaffold(
      backgroundColor: AppColors.navyDeep,
      body: Stack(
        children: [
          // Animated background
          _AnimatedBackground(controller: _orbCtrl),

          // Main scrollable content
          CustomScrollView(
            controller: _scroll,
            slivers: [
              // NAV
              SliverPersistentHeader(
                pinned: true,
                delegate: _NavBarDelegate(
                  isMobile: isMobile,
                  onFeatures: () => _scrollToSection(_featuresKey),
                  onHowItWorks: () => _scrollToSection(_howKey),
                  onArchitecture: () => _scrollToSection(_archKey),
                  onSecurity: () => _scrollToSection(_securityKey),
                ),
              ),

              // HERO
              SliverToBoxAdapter(
                child: _HeroSection(
                  heroCtrl: _heroCtrl,
                  floatCtrl: _floatCtrl,
                  liveCtrl: _liveCtrl,
                  v1: _v1,
                  v2: _v2,
                  v3: _v3,
                  totalVotes: _totalVotes,
                  isMobile: isMobile,
                ),
              ),

              // STATS STRIP
              SliverToBoxAdapter(child: _StatsStrip()),

              // FEATURES
              SliverToBoxAdapter(
                child: _FeaturesSection(key: _featuresKey, isMobile: isMobile),
              ),

              // HOW IT WORKS
              SliverToBoxAdapter(
                child: _HowItWorksSection(key: _howKey, isMobile: isMobile),
              ),

              // ARCHITECTURE
              SliverToBoxAdapter(
                child: _ArchitectureSection(key: _archKey, isMobile: isMobile),
              ),

              // SECURITY
              SliverToBoxAdapter(
                child: _SecuritySection(key: _securityKey, isMobile: isMobile),
              ),

              // CTA
              SliverToBoxAdapter(child: _CtaSection()),

              // FOOTER
              SliverToBoxAdapter(child: _Footer()),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// ANIMATED BACKGROUND
// ─────────────────────────────────────────────────────────
class _AnimatedBackground extends StatelessWidget {
  final AnimationController controller;
  const _AnimatedBackground({required this.controller});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (_, __) {
        final t = controller.value;
        return Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF040D1A), Color(0xFF0A1628), Color(0xFF0D1F3C)],
            ),
          ),
          child: Stack(
            children: [
              // Grid
              CustomPaint(painter: _GridPainter(), size: Size.infinite),
              // Orb 1
              Positioned(
                left: -100 + t * 30,
                top: -100 + t * 20,
                child: _Orb(size: 500, color: AppColors.blue, opacity: 0.2),
              ),
              // Orb 2
              Positioned(
                right: -80 - t * 20,
                bottom: -80 + t * 30,
                child: _Orb(size: 400, color: AppColors.teal, opacity: 0.18),
              ),
              // Orb 3
              Positioned(
                left: MediaQuery.of(context).size.width * 0.6,
                top: MediaQuery.of(context).size.height * 0.35 + t * 15,
                child: _Orb(size: 300, color: AppColors.accent, opacity: 0.15),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Orb extends StatelessWidget {
  final double size, opacity;
  final Color color;
  const _Orb({required this.size, required this.color, required this.opacity});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withOpacity(opacity),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(opacity * 0.5),
            blurRadius: 80,
            spreadRadius: 20,
          ),
        ],
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.accent.withOpacity(0.04)
      ..strokeWidth = 1;
    const step = 60.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_) => false;
}

// ─────────────────────────────────────────────────────────
// NAV BAR
// ─────────────────────────────────────────────────────────
class _NavBarDelegate extends SliverPersistentHeaderDelegate {
  final bool isMobile;
  final VoidCallback onFeatures, onHowItWorks, onArchitecture, onSecurity;

  const _NavBarDelegate({
    required this.isMobile,
    required this.onFeatures,
    required this.onHowItWorks,
    required this.onArchitecture,
    required this.onSecurity,
  });

  @override
  double get minExtent => 70;
  @override
  double get maxExtent => 70;
  @override
  bool shouldRebuild(_) => true;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return ClipRect(
      child: BackdropFilter(
        filter: ColorFilter.mode(Colors.transparent, BlendMode.srcOver),
        child: Container(
          height: 70,
          decoration: BoxDecoration(
            color: const Color(0xB30A1628),
            border: Border(bottom: BorderSide(color: AppColors.glassBorder)),
          ),
          padding: EdgeInsets.symmetric(horizontal: isMobile ? 20 : 60),
          child: Row(
            children: [
              // Logo
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  gradient: const LinearGradient(
                    colors: [AppColors.accent, AppColors.teal],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.accent.withOpacity(0.4),
                      blurRadius: 15,
                    ),
                  ],
                ),
                child: const Center(
                  child: Text('🗳️', style: TextStyle(fontSize: 18)),
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'MenPage',
                style: TextStyle(
                  color: AppColors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
              const Spacer(),
              if (!isMobile) ...[
                _NavLink('Features', onTap: onFeatures),
                _NavLink('How it Works', onTap: onHowItWorks),
                _NavLink('Architecture', onTap: onArchitecture),
                _NavLink('Security', onTap: onSecurity),
                const SizedBox(width: 20),
              ],
              _GetStartedBtn(small: isMobile),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavLink extends StatefulWidget {
  final String label;
  final VoidCallback onTap;
  const _NavLink(this.label, {required this.onTap});

  @override
  State<_NavLink> createState() => _NavLinkState();
}

class _NavLinkState extends State<_NavLink> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Padding(
          padding: const EdgeInsets.only(right: 28),
          child: AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 200),
            style: TextStyle(
              color: _hover ? AppColors.white : AppColors.textMuted,
              fontSize: 14,
              fontWeight: _hover ? FontWeight.w600 : FontWeight.w400,
            ),
            child: Text(widget.label),
          ),
        ),
      ),
    );
  }
}

class _GetStartedBtn extends StatefulWidget {
  final bool small;
  const _GetStartedBtn({this.small = false});

  @override
  State<_GetStartedBtn> createState() => _GetStartedBtnState();
}

class _GetStartedBtnState extends State<_GetStartedBtn> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: () => _navigateToLogin(context),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.symmetric(
            horizontal: widget.small ? 16 : 22,
            vertical: 10,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            gradient: const LinearGradient(
              colors: [AppColors.blue, AppColors.accent],
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.blue.withOpacity(_hover ? 0.7 : 0.4),
                blurRadius: _hover ? 20 : 12,
                spreadRadius: 0,
              ),
            ],
          ),
          child: Transform.translate(
            offset: Offset(0, _hover ? -1 : 0),
            child: Text(
              'Get Started →',
              style: TextStyle(
                color: AppColors.white,
                fontWeight: FontWeight.w700,
                fontSize: widget.small ? 12 : 14,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

void _navigateToLogin(BuildContext context) {
  Navigator.of(context).push(
    PageRouteBuilder(
      pageBuilder: (_, anim, __) =>
          FadeTransition(opacity: anim, child: const LoginPage()),
      transitionDuration: const Duration(milliseconds: 500),
    ),
  );
}

// ─────────────────────────────────────────────────────────
// HERO SECTION
// ─────────────────────────────────────────────────────────
class _HeroSection extends StatelessWidget {
  final AnimationController heroCtrl, floatCtrl, liveCtrl;
  final double v1, v2, v3;
  final int totalVotes;
  final bool isMobile;

  const _HeroSection({
    required this.heroCtrl,
    required this.floatCtrl,
    required this.liveCtrl,
    required this.v1,
    required this.v2,
    required this.v3,
    required this.totalVotes,
    required this.isMobile,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 700),
      padding: EdgeInsets.fromLTRB(
        isMobile ? 24 : 60,
        110,
        isMobile ? 24 : 60,
        80,
      ),
      child: isMobile
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _HeroContent(ctrl: heroCtrl),
                const SizedBox(height: 40),
                _LiveVoteCard(
                  floatCtrl: floatCtrl,
                  liveCtrl: liveCtrl,
                  v1: v1,
                  v2: v2,
                  v3: v3,
                  totalVotes: totalVotes,
                ),
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(flex: 5, child: _HeroContent(ctrl: heroCtrl)),
                Expanded(
                  flex: 4,
                  child: _LiveVoteCard(
                    floatCtrl: floatCtrl,
                    liveCtrl: liveCtrl,
                    v1: v1,
                    v2: v2,
                    v3: v3,
                    totalVotes: totalVotes,
                  ),
                ),
              ],
            ),
    );
  }
}

class _HeroContent extends StatelessWidget {
  final AnimationController ctrl;
  const _HeroContent({required this.ctrl});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: ctrl,
      builder: (_, __) {
        final fade = CurvedAnimation(
          parent: ctrl,
          curve: const Interval(0.0, 0.6),
        );
        final slide = Tween<Offset>(
          begin: const Offset(0, 0.3),
          end: Offset.zero,
        ).animate(CurvedAnimation(parent: ctrl, curve: Curves.easeOutCubic));

        return FadeTransition(
          opacity: fade,
          child: SlideTransition(
            position: slide,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.accent.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(100),
                    border: Border.all(
                      color: AppColors.accent.withOpacity(0.3),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _PulsingDot(),
                      const SizedBox(width: 8),
                      const Text(
                        'Secure Digital Election Platform',
                        style: TextStyle(
                          color: AppColors.bright,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),

                // Title
                RichText(
                  text: TextSpan(
                    style: const TextStyle(
                      fontSize: 52,
                      fontWeight: FontWeight.w900,
                      height: 1.1,
                      letterSpacing: -1.5,
                    ),
                    children: [
                      const TextSpan(
                        text: 'College\n',
                        style: TextStyle(color: AppColors.white),
                      ),
                      TextSpan(
                        text: 'Voting ',
                        style: TextStyle(
                          foreground: Paint()
                            ..shader = LinearGradient(
                              colors: [AppColors.accent, AppColors.teal],
                            ).createShader(Rect.fromLTWH(0, 0, 300, 60)),
                        ),
                      ),
                      const TextSpan(
                        text: 'System',
                        style: TextStyle(color: AppColors.white),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Sub
                const Text(
                  'A modern digital platform designed to simplify and transform '
                  'the college election process.\nTransparent, secure, and accessible for every student.',
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 16,
                    height: 1.7,
                    fontWeight: FontWeight.w300,
                  ),
                ),
                const SizedBox(height: 40),

                // Buttons
                Wrap(
                  spacing: 16,
                  runSpacing: 12,
                  children: [
                    _PrimaryButton(
                      label: 'Get Started  →',
                      onTap: () => _navigateToLogin(context),
                    ),
                    _SecondaryButton(label: '📖  Learn More'),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _PulsingDot extends StatefulWidget {
  @override
  State<_PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<_PulsingDot>
    with SingleTickerProviderStateMixin {
  late AnimationController _c;
  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(seconds: 1))
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (_, __) {
        return Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.bright.withOpacity(0.5 + _c.value * 0.5),
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────
// LIVE VOTE CARD
// ─────────────────────────────────────────────────────────
class _LiveVoteCard extends StatelessWidget {
  final AnimationController floatCtrl, liveCtrl;
  final double v1, v2, v3;
  final int totalVotes;

  const _LiveVoteCard({
    required this.floatCtrl,
    required this.liveCtrl,
    required this.v1,
    required this.v2,
    required this.v3,
    required this.totalVotes,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: floatCtrl,
      builder: (_, __) {
        return Transform.translate(
          offset: Offset(0, -8 + floatCtrl.value * 8),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // Floating badge top
              Positioned(
                top: -16,
                right: 0,
                child: _FloatBadge(
                  '✅  Vote Cast Successfully!',
                  color: AppColors.teal,
                ),
              ),
              // Main card
              _GlassCard(
                padding: const EdgeInsets.all(28),
                child: Column(
                  children: [
                    // Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Live Election Results',
                          style: TextStyle(
                            color: AppColors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                        _LiveBadge(ctrl: liveCtrl),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Candidates
                    _CandidateRow(
                      'RK',
                      'Rahul Kumar',
                      'Technology & Innovation',
                      const [Color(0xFF1565C0), Color(0xFF2196F3)],
                      v1,
                      true,
                    ),
                    const SizedBox(height: 10),
                    _CandidateRow(
                      'PS',
                      'Priya Singh',
                      'Student Welfare',
                      const [Color(0xFF00838F), Color(0xFF00BCD4)],
                      v2,
                      false,
                    ),
                    const SizedBox(height: 10),
                    _CandidateRow(
                      'AM',
                      'Aryan Mehta',
                      'Campus Development',
                      const [Color(0xFF1B5E20), Color(0xFF43A047)],
                      v3,
                      false,
                    ),

                    const SizedBox(height: 20),
                    Divider(color: AppColors.glassBorder),
                    const SizedBox(height: 16),

                    // Stats
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _MiniStat('$totalVotes', 'Total Votes'),
                        _MiniStat('82%', 'Turnout'),
                        _MiniStat('3h', 'Remaining'),
                      ],
                    ),
                  ],
                ),
              ),
              // Floating badge bottom
              Positioned(
                bottom: -14,
                left: 0,
                child: _FloatBadge(
                  '🔒  Secure & Encrypted',
                  color: AppColors.blue,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _FloatBadge extends StatelessWidget {
  final String text;
  final Color color;
  const _FloatBadge(this.text, {required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.4)),
        boxShadow: [BoxShadow(color: color.withOpacity(0.2), blurRadius: 12)],
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: AppColors.white,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _LiveBadge extends StatelessWidget {
  final AnimationController ctrl;
  const _LiveBadge({required this.ctrl});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: ctrl,
      builder: (_, __) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.teal.withOpacity(0.2),
            borderRadius: BorderRadius.circular(100),
            border: Border.all(
              color: AppColors.teal.withOpacity(0.3 + ctrl.value * 0.3),
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.teal.withOpacity(ctrl.value * 0.3),
                blurRadius: 10,
                spreadRadius: 2,
              ),
            ],
          ),
          child: const Text(
            '● LIVE',
            style: TextStyle(
              color: AppColors.teal,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        );
      },
    );
  }
}

class _CandidateRow extends StatelessWidget {
  final String initials, name, party;
  final List<Color> colors;
  final double percent;
  final bool isLeading;

  const _CandidateRow(
    this.initials,
    this.name,
    this.party,
    this.colors,
    this.percent,
    this.isLeading,
  );

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: isLeading
            ? AppColors.accent.withOpacity(0.1)
            : Colors.transparent,
        border: Border.all(
          color: isLeading
              ? AppColors.accent.withOpacity(0.3)
              : Colors.transparent,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(colors: colors),
            ),
            child: Center(
              child: Text(
                initials,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    color: AppColors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                Text(
                  party,
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${(percent * 100).toStringAsFixed(0)}%',
                style: const TextStyle(
                  color: AppColors.bright,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 4),
              SizedBox(
                width: 70,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: percent,
                    backgroundColor: Colors.white.withOpacity(0.1),
                    valueColor: AlwaysStoppedAnimation(
                      LinearGradient(
                        colors: [AppColors.accent, AppColors.teal],
                      ).colors[0],
                    ),
                    minHeight: 5,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String value, label;
  const _MiniStat(this.value, this.label);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: AppColors.bright,
            fontWeight: FontWeight.w800,
            fontSize: 20,
            fontFamily: 'Roboto',
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(color: AppColors.textMuted, fontSize: 10),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────
// STATS STRIP
// ─────────────────────────────────────────────────────────
class _StatsStrip extends StatefulWidget {
  @override
  State<_StatsStrip> createState() => _StatsStripState();
}

class _StatsStripState extends State<_StatsStrip>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  final _stats = [
    {'num': '5000+', 'label': 'Students Registered'},
    {'num': '99%', 'label': 'Uptime Guaranteed'},
    {'num': '100%', 'label': 'Secure Votes'},
    {'num': '24/7', 'label': 'Live Monitoring'},
  ];

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) {
        _ctrl.forward();
      }
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;
    return Container(
      decoration: BoxDecoration(
        border: Border.symmetric(
          horizontal: BorderSide(color: AppColors.glassBorder),
        ),
      ),
      child: isMobile
          ? Wrap(
              children: _stats
                  .asMap()
                  .entries
                  .map(
                    (e) => SizedBox(
                      width: MediaQuery.of(context).size.width / 2,
                      child: _StatBox(
                        e.value['num']!,
                        e.value['label']!,
                        _ctrl,
                        e.key * 0.15,
                      ),
                    ),
                  )
                  .toList(),
            )
          : Row(
              children: _stats
                  .asMap()
                  .entries
                  .map(
                    (e) => Expanded(
                      child: _StatBox(
                        e.value['num']!,
                        e.value['label']!,
                        _ctrl,
                        e.key * 0.15,
                      ),
                    ),
                  )
                  .toList(),
            ),
    );
  }
}

class _StatBox extends StatefulWidget {
  final String num, label;
  final AnimationController ctrl;
  final double delay;
  const _StatBox(this.num, this.label, this.ctrl, this.delay);

  @override
  State<_StatBox> createState() => _StatBoxState();
}

class _StatBoxState extends State<_StatBox> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedBuilder(
        animation: widget.ctrl,
        builder: (_, __) {
          final fade = CurvedAnimation(
            parent: widget.ctrl,
            curve: Interval(
              widget.delay,
              widget.delay + 0.5,
              curve: Curves.easeOut,
            ),
          );
          return AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
            color: _hover
                ? AppColors.accent.withOpacity(0.06)
                : Colors.transparent,
            child: FadeTransition(
              opacity: fade,
              child: Column(
                children: [
                  Text(
                    widget.num,
                    style: const TextStyle(
                      color: AppColors.bright,
                      fontWeight: FontWeight.w900,
                      fontSize: 36,
                      fontFamily: 'Roboto',
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    widget.label,
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 13,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// FEATURES SECTION
// ─────────────────────────────────────────────────────────
class _FeaturesSection extends StatelessWidget {
  final bool isMobile;
  const _FeaturesSection({super.key, required this.isMobile});

  static const _features = [
    _Feature(
      '🆔',
      'Voter Registration',
      'Students register as voters by submitting required details through a simple and secure process.',
      Color(0xFF1565C0),
    ),
    _Feature(
      '🏆',
      'Candidate Registration',
      'Students can apply as candidates to participate in elections through this feature.',
      Color(0xFF00838F),
    ),
    _Feature(
      '🔐',
      'Secure Online Voting',
      'Registered voters cast their votes through an encrypted and secure election section.',
      Color(0xFF2196F3),
    ),
    _Feature(
      '👥',
      'Candidate Profiles',
      'View detailed candidate profiles and important information before casting your vote.',
      Color(0xFFFF8F00),
    ),
    _Feature(
      '📊',
      'Live Election Results',
      'Real-time vote counting with visual charts — check results as they happen instantly.',
      Color(0xFF2E7D32),
    ),
    _Feature(
      '📚',
      'Knowledge Base',
      'Voting rules, election guidelines, and system usage instructions — all in one place.',
      Color(0xFF6A1B9A),
    ),
    _Feature(
      '🔔',
      'Notification System',
      'Receive important election announcements and real-time updates on the platform.',
      Color(0xFFBF360C),
    ),
    _Feature(
      '🖥️',
      'User Dashboard',
      'A clean, intuitive dashboard for easy navigation of all available system features.',
      Color(0xFF00695C),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final cols = isMobile
        ? 1
        : (MediaQuery.of(context).size.width > 1100 ? 4 : 2);
    return _SectionWrapper(
      tag: '✦ Key Features',
      title: 'Everything you need\nfor a fair election',
      subtitle:
          'Powerful features to make college elections secure, transparent, and accessible.',
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.only(top: 48),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: cols,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: isMobile ? 3.5 : 1.4,
        ),
        itemCount: _features.length,
        itemBuilder: (_, i) => _FeatureCard(_features[i], i + 1),
      ),
    );
  }
}

class _Feature {
  final String icon, title, desc;
  final Color color;
  const _Feature(this.icon, this.title, this.desc, this.color);
}

class _FeatureCard extends StatefulWidget {
  final _Feature feature;
  final int num;
  const _FeatureCard(this.feature, this.num);

  @override
  State<_FeatureCard> createState() => _FeatureCardState();
}

class _FeatureCardState extends State<_FeatureCard> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        transform: Matrix4.translationValues(0, _hover ? -6 : 0, 0),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: AppColors.glass,
          border: Border.all(
            color: _hover
                ? widget.feature.color.withOpacity(0.5)
                : AppColors.glassBorder,
          ),
          boxShadow: _hover
              ? [
                  BoxShadow(
                    color: widget.feature.color.withOpacity(0.15),
                    blurRadius: 30,
                  ),
                ]
              : [],
        ),
        child: Stack(
          children: [
            // Big background number
            Positioned(
              right: 0,
              top: -4,
              child: Text(
                '${widget.num < 10 ? "0" : ""}${widget.num}',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.03),
                  fontSize: 52,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: widget.feature.color.withOpacity(0.18),
                  ),
                  child: Center(
                    child: Text(
                      widget.feature.icon,
                      style: const TextStyle(fontSize: 22),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  widget.feature.title,
                  style: const TextStyle(
                    color: AppColors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: Text(
                    widget.feature.desc,
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 12.5,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// HOW IT WORKS
// ─────────────────────────────────────────────────────────
class _HowItWorksSection extends StatelessWidget {
  final bool isMobile;
  const _HowItWorksSection({super.key, required this.isMobile});

  static const _steps = [
    _Step(
      '1',
      'Open the Web Application',
      'Access the MenPage from any browser on mobile or desktop.',
    ),
    _Step(
      '2',
      'Read Introduction Page',
      'Learn about the system, its features, and how it ensures fair elections.',
    ),
    _Step(
      '3',
      'Login / Sign Up',
      'Create your account or log in with your existing college credentials.',
    ),
    _Step(
      '4',
      'Access Your Dashboard',
      'Navigate to your personalized dashboard with all available features.',
    ),
    _Step(
      '5',
      'Register & Participate',
      'Register as voter or candidate, view profiles, and cast your secure vote.',
    ),
    _Step(
      '6',
      'View Live Results',
      'Check real-time election results as votes are securely stored in Firebase.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white.withOpacity(0.02),
      child: _SectionWrapper(
        tag: '✦ Working Process',
        title: 'How it works',
        subtitle:
            'A simple 6-step process from opening the app to casting your vote securely.',
        child: Padding(
          padding: const EdgeInsets.only(top: 48),
          child: isMobile
              ? Column(children: _steps.map((s) => _StepRow(s)).toList())
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        children: _steps.map((s) => _StepRow(s)).toList(),
                      ),
                    ),
                    const SizedBox(width: 60),
                    Expanded(child: _DashboardPreview()),
                  ],
                ),
        ),
      ),
    );
  }
}

class _Step {
  final String num, title, desc;
  const _Step(this.num, this.title, this.desc);
}

class _StepRow extends StatefulWidget {
  final _Step step;
  const _StepRow(this.step);

  @override
  State<_StepRow> createState() => _StepRowState();
}

class _StepRowState extends State<_StepRow> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 24),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _hover
                        ? AppColors.accent
                        : AppColors.accent.withOpacity(0.15),
                    border: Border.all(
                      color: AppColors.accent.withOpacity(_hover ? 1 : 0.4),
                      width: 2,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      widget.step.num,
                      style: TextStyle(
                        color: _hover ? Colors.white : AppColors.bright,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
                if (widget.step.num != '6')
                  Container(
                    width: 2,
                    height: 30,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          AppColors.accent.withOpacity(0.5),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.step.title,
                      style: const TextStyle(
                        color: AppColors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.step.desc,
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 13,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardPreview extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.white.withOpacity(0.04),
        border: Border.all(color: AppColors.glassBorder),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 40),
        ],
      ),
      child: Column(
        children: [
          // Top bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(20),
              ),
              color: Colors.white.withOpacity(0.04),
            ),
            child: Row(
              children: [
                _dot(const Color(0xFFFF5F57)),
                const SizedBox(width: 6),
                _dot(const Color(0xFFFFBD2E)),
                const SizedBox(width: 6),
                _dot(const Color(0xFF28CA41)),
                const SizedBox(width: 14),
                const Text(
                  'Dashboard — MenPage',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 11),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '📊  Election Overview',
                  style: TextStyle(
                    color: AppColors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(child: _DashMiniCard('1,248', 'Total Votes')),
                    const SizedBox(width: 10),
                    Expanded(child: _DashMiniCard('82%', 'Turnout')),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(child: _DashMiniCard('3', 'Candidates')),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _DashMiniCard(
                        'Live',
                        'Status',
                        valueColor: AppColors.teal,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: Colors.white.withOpacity(0.03),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'VOTE DISTRIBUTION',
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 10,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: 10),
                      _BarRow('Rahul K.', 0.48),
                      const SizedBox(height: 6),
                      _BarRow('Priya S.', 0.35),
                      const SizedBox(height: 6),
                      _BarRow('Aryan M.', 0.17),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _dot(Color c) => Container(
    width: 10,
    height: 10,
    decoration: BoxDecoration(color: c, shape: BoxShape.circle),
  );
}

class _DashMiniCard extends StatelessWidget {
  final String value, label;
  final Color? valueColor;
  const _DashMiniCard(this.value, this.label, {this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: Colors.white.withOpacity(0.05),
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: TextStyle(
              color: valueColor ?? AppColors.bright,
              fontWeight: FontWeight.w800,
              fontSize: 18,
            ),
          ),
          Text(
            label,
            style: const TextStyle(color: AppColors.textMuted, fontSize: 10),
          ),
        ],
      ),
    );
  }
}

class _BarRow extends StatelessWidget {
  final String label;
  final double value;
  const _BarRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 60,
          child: Text(
            label,
            style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: value,
              backgroundColor: Colors.white.withOpacity(0.08),
              valueColor: const AlwaysStoppedAnimation(AppColors.accent),
              minHeight: 6,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '${(value * 100).toInt()}%',
          style: const TextStyle(
            color: AppColors.bright,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────
// ARCHITECTURE SECTION
// ─────────────────────────────────────────────────────────
class _ArchitectureSection extends StatelessWidget {
  final bool isMobile;
  const _ArchitectureSection({super.key, required this.isMobile});

  static const _archs = [
    _Arch(
      '📱',
      'Frontend',
      'Modern, responsive UI built with Flutter Web & Mobile for a smooth cross-platform experience.',
      ['Flutter', 'Dart', 'Responsive'],
    ),
    _Arch(
      '⚙️',
      'Backend',
      'Powered by Firebase — handling authentication, real-time database operations, and server-side logic.',
      ['Firebase', 'Auth', 'Cloud Functions'],
    ),
    _Arch(
      '🗄️',
      'Database',
      'Secure cloud database storing voter data, candidate profiles, voting records, and real-time results.',
      ['Firestore', 'Real-time', 'Encrypted'],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return _SectionWrapper(
      tag: '✦ System Architecture',
      title: 'Built on modern\ntechnology',
      subtitle:
          'Three core components delivering a seamless and secure voting experience.',
      child: Padding(
        padding: const EdgeInsets.only(top: 48),
        child: isMobile
            ? Column(
                children: _archs
                    .map(
                      (a) => Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: _ArchCard(a),
                      ),
                    )
                    .toList(),
              )
            : Row(
                children: _archs
                    .map(
                      (a) => Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(right: 16),
                          child: _ArchCard(a),
                        ),
                      ),
                    )
                    .toList(),
              ),
      ),
    );
  }
}

class _Arch {
  final String icon, title, desc;
  final List<String> tags;
  const _Arch(this.icon, this.title, this.desc, this.tags);
}

class _ArchCard extends StatefulWidget {
  final _Arch arch;
  const _ArchCard(this.arch);

  @override
  State<_ArchCard> createState() => _ArchCardState();
}

class _ArchCardState extends State<_ArchCard> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        transform: Matrix4.translationValues(0, _hover ? -4 : 0, 0),
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: AppColors.glass,
          border: Border(
            top: BorderSide(
              color: _hover ? AppColors.accent : AppColors.glassBorder,
            ),
            left: BorderSide(color: AppColors.glassBorder),
            right: BorderSide(color: AppColors.glassBorder),
            bottom: BorderSide(
              color: _hover ? AppColors.teal : AppColors.glassBorder,
              width: _hover ? 3 : 1,
            ),
          ),
        ),
        child: Column(
          children: [
            Text(widget.arch.icon, style: const TextStyle(fontSize: 40)),
            const SizedBox(height: 14),
            Text(
              widget.arch.title,
              style: const TextStyle(
                color: AppColors.white,
                fontWeight: FontWeight.w800,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              widget.arch.desc,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textMuted,
                fontSize: 13,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: widget.arch.tags
                  .map(
                    (t) => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(100),
                        color: AppColors.accent.withOpacity(0.12),
                        border: Border.all(
                          color: AppColors.accent.withOpacity(0.25),
                        ),
                      ),
                      child: Text(
                        t,
                        style: const TextStyle(
                          color: AppColors.bright,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// SECURITY SECTION
// ─────────────────────────────────────────────────────────
class _SecuritySection extends StatelessWidget {
  final bool isMobile;
  const _SecuritySection({super.key, required this.isMobile});

  static const _secs = [
    _Sec(
      '🔐',
      'Secure Authentication',
      'Login and signup authentication ensures only authorized and verified users can access the voting platform.',
    ),
    _Sec(
      '1️⃣',
      'One Person, One Vote',
      'Each registered voter can cast exactly one vote per election — duplicate voting is completely prevented.',
    ),
    _Sec(
      '🛡️',
      'Secure Database Rules',
      'Firebase security rules protect all stored data from unauthorized access, ensuring complete data integrity.',
    ),
    _Sec(
      '⚖️',
      'Transparent Voting',
      'The system ensures the voting process is fully transparent and fair for all candidates and participants.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white.withOpacity(0.015),
      child: _SectionWrapper(
        tag: '✦ Security',
        title: 'Security you\ncan trust',
        subtitle:
            'Multiple layers of protection ensure every vote is authentic and tamper-proof.',
        child: Padding(
          padding: const EdgeInsets.only(top: 48),
          child: isMobile
              ? Column(
                  children: _secs
                      .map(
                        (s) => Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: _SecCard(s),
                        ),
                      )
                      .toList(),
                )
              : GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 3,
                  children: _secs.map((s) => _SecCard(s)).toList(),
                ),
        ),
      ),
    );
  }
}

class _Sec {
  final String icon, title, desc;
  const _Sec(this.icon, this.title, this.desc);
}

class _SecCard extends StatefulWidget {
  final _Sec sec;
  const _SecCard(this.sec);

  @override
  State<_SecCard> createState() => _SecCardState();
}

class _SecCardState extends State<_SecCard> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: _hover ? AppColors.teal.withOpacity(0.05) : AppColors.glass,
          border: Border.all(
            color: _hover
                ? AppColors.teal.withOpacity(0.4)
                : AppColors.glassBorder,
          ),
        ),
        child: Row(
          children: [
            Text(widget.sec.icon, style: const TextStyle(fontSize: 30)),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    widget.sec.title,
                    style: const TextStyle(
                      color: AppColors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    widget.sec.desc,
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 12,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// CTA SECTION
// ─────────────────────────────────────────────────────────
class _CtaSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 100, horizontal: 40),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Glow
          Container(
            width: 500,
            height: 300,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.accent.withOpacity(0.15),
                  Colors.transparent,
                ],
              ),
            ),
          ),
          Column(
            children: [
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: const TextStyle(
                    fontSize: 44,
                    fontWeight: FontWeight.w900,
                    height: 1.15,
                    letterSpacing: -1,
                  ),
                  children: [
                    const TextSpan(
                      text: 'Ready to cast\nyour ',
                      style: TextStyle(color: AppColors.white),
                    ),
                    TextSpan(
                      text: 'vote?',
                      style: TextStyle(
                        foreground: Paint()
                          ..shader = LinearGradient(
                            colors: [AppColors.accent, AppColors.teal],
                          ).createShader(Rect.fromLTWH(0, 0, 200, 60)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Join thousands of students participating in transparent\nand fair college elections.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 16,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 48),
              _AnimatedCtaButton(),
            ],
          ),
        ],
      ),
    );
  }
}

class _AnimatedCtaButton extends StatefulWidget {
  @override
  State<_AnimatedCtaButton> createState() => _AnimatedCtaBtnState();
}

class _AnimatedCtaBtnState extends State<_AnimatedCtaButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  bool _hover = false;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: () => _navigateToLogin(context),
        child: AnimatedBuilder(
          animation: _ctrl,
          builder: (_, __) {
            return AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              transform: Matrix4.translationValues(0, _hover ? -4 : 0, 0)
                ..scale(_hover ? 1.03 : 1.0),
              padding: const EdgeInsets.symmetric(horizontal: 52, vertical: 20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                gradient: LinearGradient(
                  colors: const [
                    AppColors.blue,
                    AppColors.accent,
                    AppColors.teal,
                  ],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  stops: [
                    (math.sin(_ctrl.value * math.pi * 2) * 0.5 + 0.5) * 0.3,
                    0.5,
                    1 - (math.sin(_ctrl.value * math.pi * 2) * 0.5 + 0.5) * 0.3,
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.blue.withOpacity(_hover ? 0.7 : 0.5),
                    blurRadius: _hover ? 40 : 20,
                    spreadRadius: 0,
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Get Started Now',
                    style: TextStyle(
                      color: AppColors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(width: 12),
                  AnimatedBuilder(
                    animation: _ctrl,
                    builder: (_, __) => Transform.translate(
                      offset: Offset(
                        math.sin(_ctrl.value * math.pi * 4) * 4,
                        0,
                      ),
                      child: const Text(
                        '→',
                        style: TextStyle(color: AppColors.white, fontSize: 20),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// FOOTER
// ─────────────────────────────────────────────────────────
class _Footer extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 24 : 60,
        vertical: 36,
      ),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.glassBorder)),
      ),
      child: isMobile
          ? Column(
              children: [
                _logoRow(),
                const SizedBox(height: 12),
                const Text(
                  'Built with Flutter & Firebase • Secure Digital Elections',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                const Text(
                  '© 2025 MenPage. All rights reserved.',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                  textAlign: TextAlign.center,
                ),
              ],
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _logoRow(),
                const Text(
                  'Built with Flutter & Firebase • Secure Digital Elections',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                ),
                const Text(
                  '© 2025 MenPage. All rights reserved.',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                ),
              ],
            ),
    );
  }

  Widget _logoRow() => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(7),
          gradient: const LinearGradient(
            colors: [AppColors.accent, AppColors.teal],
          ),
        ),
        child: const Center(child: Text('🗳️', style: TextStyle(fontSize: 14))),
      ),
      const SizedBox(width: 10),
      const Text(
        'MenPage',
        style: TextStyle(
          color: AppColors.white,
          fontWeight: FontWeight.w700,
          fontSize: 14,
        ),
      ),
    ],
  );
}

// ─────────────────────────────────────────────────────────
// REUSABLE WIDGETS
// ─────────────────────────────────────────────────────────
class _SectionWrapper extends StatelessWidget {
  final String tag, title, subtitle;
  final Widget child;

  const _SectionWrapper({
    required this.tag,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 24 : 60,
        vertical: 80,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            tag,
            style: const TextStyle(
              color: AppColors.bright,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 3,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            style: const TextStyle(
              color: AppColors.white,
              fontWeight: FontWeight.w900,
              fontSize: 34,
              height: 1.2,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            subtitle,
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 15,
              height: 1.7,
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class _GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const _GlassCard({required this.child, required this.padding});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: Colors.white.withOpacity(0.05),
        border: Border.all(color: AppColors.glassBorder),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.4), blurRadius: 40),
        ],
      ),
      child: child,
    );
  }
}

class _PrimaryButton extends StatefulWidget {
  final String label;
  final VoidCallback onTap;
  const _PrimaryButton({required this.label, required this.onTap});

  @override
  State<_PrimaryButton> createState() => _PrimaryBtnState();
}

class _PrimaryBtnState extends State<_PrimaryButton> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          transform: Matrix4.translationValues(0, _hover ? -3 : 0, 0),
          padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: const LinearGradient(
              colors: [AppColors.blue, AppColors.accent],
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.blue.withOpacity(_hover ? 0.7 : 0.5),
                blurRadius: _hover ? 30 : 15,
              ),
            ],
          ),
          child: Text(
            widget.label,
            style: const TextStyle(
              color: AppColors.white,
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
          ),
        ),
      ),
    );
  }
}

class _SecondaryButton extends StatefulWidget {
  final String label;
  const _SecondaryButton({required this.label});

  @override
  State<_SecondaryButton> createState() => _SecBtnState();
}

class _SecBtnState extends State<_SecondaryButton> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        transform: Matrix4.translationValues(0, _hover ? -2 : 0, 0),
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: _hover
              ? Colors.white.withOpacity(0.12)
              : Colors.white.withOpacity(0.07),
          border: Border.all(color: AppColors.glassBorder),
        ),
        child: Text(
          widget.label,
          style: const TextStyle(
            color: AppColors.white,
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// LOGIN PAGE (placeholder)
// ─────────────────────────────────────────────────────────
class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.navyDeep,
      body: Stack(
        children: [
          _AnimatedBackground(
            controller: AnimationController(
              vsync: Navigator.of(context),
              duration: const Duration(seconds: 10),
            )..repeat(reverse: true),
          ),
          Center(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 420),
              margin: const EdgeInsets.all(24),
              padding: const EdgeInsets.all(40),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                color: Colors.white.withOpacity(0.05),
                border: Border.all(color: AppColors.glassBorder),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.5),
                    blurRadius: 50,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: const LinearGradient(
                        colors: [AppColors.accent, AppColors.teal],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.accent.withOpacity(0.4),
                          blurRadius: 20,
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Text('🗳️', style: TextStyle(fontSize: 28)),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Welcome Back',
                    style: TextStyle(
                      color: AppColors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 26,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Sign in to MenPage',
                    style: TextStyle(color: AppColors.textMuted, fontSize: 14),
                  ),
                  const SizedBox(height: 32),

                  // Email field
                  _TextField(hint: 'College Email', icon: Icons.email_outlined),
                  const SizedBox(height: 14),
                  _TextField(
                    hint: 'Password',
                    icon: Icons.lock_outlined,
                    obscure: true,
                  ),
                  const SizedBox(height: 24),

                  // Login button
                  GestureDetector(
                    onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Login successful! Redirecting to Dashboard...',
                        ),
                        backgroundColor: AppColors.teal,
                      ),
                    ),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        gradient: const LinearGradient(
                          colors: [AppColors.blue, AppColors.accent],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.blue.withOpacity(0.5),
                            blurRadius: 20,
                          ),
                        ],
                      ),
                      child: const Center(
                        child: Text(
                          'Sign In',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    "Don't have an account? Sign Up",
                    style: TextStyle(color: AppColors.bright, fontSize: 13),
                  ),
                  const SizedBox(height: 20),

                  // Back button
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.arrow_back,
                          color: AppColors.textMuted,
                          size: 16,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Back to Introduction',
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TextField extends StatelessWidget {
  final String hint;
  final IconData icon;
  final bool obscure;
  const _TextField({
    required this.hint,
    required this.icon,
    this.obscure = false,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      obscureText: obscure,
      style: const TextStyle(color: AppColors.white, fontSize: 14),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 14),
        prefixIcon: Icon(icon, color: AppColors.textMuted, size: 20),
        filled: true,
        fillColor: Colors.white.withOpacity(0.05),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: AppColors.glassBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: AppColors.glassBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.accent),
        ),
      ),
    );
  }
}
