// lib/screens/knowledge_base_screen.dart
// Add karo: Navigator.push(context, MaterialPageRoute(builder: (_) => const KnowledgeBase()));

import 'package:flutter/material.dart';

class KnowledgeBase extends StatefulWidget {
  const KnowledgeBase({super.key});

  @override
  State<KnowledgeBase> createState() => _KnowledgeBaseScreenState();
}

class _KnowledgeBaseScreenState extends State<KnowledgeBase>
    with TickerProviderStateMixin {
  late AnimationController _headerController;
  late AnimationController _listController;
  late Animation<double> _headerFade;
  late Animation<Offset> _headerSlide;

  int? _expandedIndex;

  final List<Map<String, dynamic>> _sections = [
    {
      'icon': '🗳️',
      'title': 'Eligibility Rules',
      'color': Color(0xFF4F46E5),
      'lightColor': Color(0xFFEEF2FF),
      'borderColor': Color(0xFFC7D2FE),
      'points': [
        'Sirf officially enrolled students vote kar sakte hain.',
        'Registration Number format 12518230XX hona zaroori hai.',
        'Har student sirf ek baar register kar sakta hai.',
        'Duplicate registration number bilkul accept nahi hoga.',
        'Registration ke waqt valid college email zaroori hai.',
        'Suspended ya expelled students eligible nahi hain.',
      ],
    },
    {
      'icon': '📅',
      'title': 'Voting Process',
      'color': Color(0xFF0891B2),
      'lightColor': Color(0xFFECFEFF),
      'borderColor': Color(0xFFA5F3FC),
      'points': [
        'Voting sirf announced election dates par hogi.',
        'Har registered student ko ek hi vote milega.',
        'Vote submit hone ke baad change nahi hoga.',
        'Voting anonymously hogi — kisi ko pata nahi chalega.',
        'Vote cast ka exact timestamp record hoga.',
        'Voting window band hone ke baad koi vote accept nahi hoga.',
      ],
    },
    {
      'icon': '🧾',
      'title': 'Candidate Rules',
      'color': Color(0xFF059669),
      'lightColor': Color(0xFFECFDF5),
      'borderColor': Color(0xFFA7F3D0),
      'points': [
        'Candidate bhi enrolled student hona chahiye.',
        'Nomination form official deadline se pehle submit karna hoga.',
        'Ek student sirf ek post ke liye apply kar sakta hai.',
        'Candidate apna khud ka vote de sakta hai.',
        'Campaign sirf allowed areas aur platforms par hogi.',
        'Paid promotion ya bribery strictly banned hai.',
      ],
    },
    {
      'icon': '🔒',
      'title': 'Security & Fairness',
      'color': Color(0xFF7C3AED),
      'lightColor': Color(0xFFF5F3FF),
      'borderColor': Color(0xFFDDD6FE),
      'points': [
        'Har vote encrypted aur secure database mein store hoga.',
        'Koi bhi doosre ka vote nahi de sakta.',
        'System mein double-voting technically impossible hai.',
        'Har action ka server-side timestamp log hota hai.',
        'Firestore security rules backend par bhi enforce hain.',
        'Election results officially announce hone tak hidden rahenge.',
      ],
    },
    {
      'icon': '⚠️',
      'title': 'Disqualification Rules',
      'color': Color(0xFFDC2626),
      'lightColor': Color(0xFFFEF2F2),
      'borderColor': Color(0xFFFECACA),
      'points': [
        'Fake registration number use karna — immediate ban.',
        'Kisi aur ka account use karna — disqualified.',
        'System ko hack ya manipulate karne ki koshish — banned.',
        'Voting period ke baad vote dene ki koshish — rejected.',
        'Ek se zyada accounts banana — sabhi accounts block.',
        'False information submit karna — election committee action legi.',
      ],
    },
    {
      'icon': '📊',
      'title': 'Result Declaration',
      'color': Color(0xFFD97706),
      'lightColor': Color(0xFFFFFBEB),
      'borderColor': Color(0xFFFDE68A),
      'points': [
        'Results voting period khatam hone ke baad declare honge.',
        'Highest votes wala candidate winner hoga.',
        'Tie hone par election committee faisla karegi.',
        'Results official college portal par publish honge.',
        'Koi bhi result ko 48 hours mein challenge kar sakta hai.',
        'Final results college administration approve karegi.',
      ],
    },
  ];

  @override
  void initState() {
    super.initState();

    _headerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _listController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _headerFade = CurvedAnimation(
      parent: _headerController,
      curve: Curves.easeOut,
    );
    _headerSlide = Tween<Offset>(
      begin: const Offset(0, -0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _headerController,
      curve: Curves.easeOut,
    ));

    _headerController.forward();
    Future.delayed(const Duration(milliseconds: 300), () {
      _listController.forward();
    });
  }

  @override
  void dispose() {
    _headerController.dispose();
    _listController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: CustomScrollView(
        slivers: [
          _buildSliverAppBar(),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) => _buildAnimatedCard(index),
                childCount: _sections.length,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSliverAppBar() {
    return SliverAppBar(
      expandedHeight: 200,
      pinned: true,
      backgroundColor: const Color(0xFF1A237E),
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF1A237E), Color(0xFF3949AB), Color(0xFF1565C0)],
            ),
          ),
          child: SafeArea(
            child: FadeTransition(
              opacity: _headerFade,
              child: SlideTransition(
                position: _headerSlide,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 40),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.3),
                          width: 1.5,
                        ),
                      ),
                      child: const Text('🏛️',
                          style: TextStyle(fontSize: 36)),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Voting Knowledge Base',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'College E-Voting System — Rules & Guidelines',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        title: const Text(
          'Knowledge Base',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
        onPressed: () => Navigator.pop(context),
      ),
    );
  }

  Widget _buildAnimatedCard(int index) {
    final section = _sections[index];
    final isExpanded = _expandedIndex == index;

    return AnimatedBuilder(
      animation: _listController,
      builder: (context, child) {
        final delay = (index * 0.15).clamp(0.0, 1.0);
        final start = delay;
        final end = (delay + 0.5).clamp(0.0, 1.0);

        final itemAnimation = CurvedAnimation(
          parent: _listController,
          curve: Interval(start, end, curve: Curves.easeOutBack),
        );

        return FadeTransition(
          opacity: itemAnimation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.3, 0),
              end: Offset.zero,
            ).animate(itemAnimation),
            child: child,
          ),
        );
      },
      child: _buildCard(index, section, isExpanded),
    );
  }

  Widget _buildCard(
      int index, Map<String, dynamic> section, bool isExpanded) {
    final color = section['color'] as Color;
    final lightColor = section['lightColor'] as Color;
    final borderColor = section['borderColor'] as Color;
    final points = section['points'] as List<String>;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isExpanded ? color.withOpacity(0.4) : Colors.grey.shade200,
          width: isExpanded ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: isExpanded
                ? color.withOpacity(0.15)
                : Colors.black.withOpacity(0.04),
            blurRadius: isExpanded ? 16 : 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Column(
          children: [
            // ── Header ──
            InkWell(
              onTap: () {
                setState(() {
                  _expandedIndex = isExpanded ? null : index;
                });
              },
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: isExpanded ? lightColor : Colors.white,
                  border: isExpanded
                      ? Border(
                          bottom: BorderSide(
                              color: borderColor, width: 1))
                      : null,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: isExpanded ? color : lightColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: Text(
                          section['icon'],
                          style: const TextStyle(fontSize: 22),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            section['title'],
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: isExpanded
                                  ? color
                                  : const Color(0xFF1E293B),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${points.length} rules',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    AnimatedRotation(
                      turns: isExpanded ? 0.5 : 0,
                      duration: const Duration(milliseconds: 300),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: isExpanded
                              ? color.withOpacity(0.1)
                              : Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.keyboard_arrow_down,
                          color: isExpanded ? color : Colors.grey.shade400,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ── Expandable Content ──
            AnimatedSize(
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeInOut,
              child: isExpanded
                  ? Container(
                      color: lightColor,
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                      child: Column(
                        children: points.asMap().entries.map((entry) {
                          return _buildPoint(
                              entry.key, entry.value, color, borderColor);
                        }).toList(),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPoint(
      int index, String text, Color color, Color borderColor) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 200 + (index * 60)),
      curve: Curves.easeOut,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 10 * (1 - value)),
            child: child,
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(top: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: borderColor, width: 1),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Center(
                child: Text(
                  '${index + 1}',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                text,
                style: const TextStyle(
                  fontSize: 13.5,
                  color: Color(0xFF334155),
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}