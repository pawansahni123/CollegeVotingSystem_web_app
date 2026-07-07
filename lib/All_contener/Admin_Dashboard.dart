import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:math' as math;
import 'dart:ui';

// ============================================================
// ADMIN DASHBOARD
// ============================================================
class AdminDashboard extends StatefulWidget {
  const AdminDashboard({Key? key}) : super(key: key);

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard>
    with TickerProviderStateMixin {
  late AnimationController _bgController;
  late List<AnimationController> _cardControllers;
  late List<Animation<double>> _cardAnims;

  final List<_AdminCard> _cards = [
    _AdminCard(
      title: 'Manage Voters',
      subtitle: 'Approve, reject & view voter list',
      icon: Icons.people_alt_rounded,
      color1: const Color(0xFF1565C0),
      color2: const Color(0xFF42A5F5),
      badge: 'voters',
    ),
    _AdminCard(
      title: 'Manage Candidates',
      subtitle: 'Add, edit & delete candidates',
      icon: Icons.person_pin_rounded,
      color1: const Color(0xFF6A1B9A),
      color2: const Color(0xFFCE93D8),
      badge: 'candidates',
    ),
    _AdminCard(
      title: 'Control Elections',
      subtitle: 'Start / stop voting anytime',
      icon: Icons.how_to_vote_rounded,
      color1: const Color(0xFF1B5E20),
      color2: const Color(0xFF66BB6A),
      badge: null,
    ),
    _AdminCard(
      title: 'View Results',
      subtitle: 'Live vote counts & winner',
      icon: Icons.bar_chart_rounded,
      color1: const Color(0xFFE65100),
      color2: const Color(0xFFFFA726),
      badge: null,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _bgController =
        AnimationController(vsync: this, duration: const Duration(seconds: 15))
          ..repeat();

    _cardControllers = List.generate(
      _cards.length,
      (_) => AnimationController(
          vsync: this, duration: const Duration(milliseconds: 600)),
    );
    _cardAnims = _cardControllers
        .map((c) => CurvedAnimation(parent: c, curve: Curves.easeOut))
        .toList();

    for (int i = 0; i < _cardControllers.length; i++) {
      Future.delayed(Duration(milliseconds: 150 + i * 120),
          () { if (mounted) _cardControllers[i].forward(); });
    }
  }

  @override
  void dispose() {
    _bgController.dispose();
    for (var c in _cardControllers) { c.dispose(); }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(children: [
        _buildBg(),
        SafeArea(
          child: Column(children: [
            _buildHeader(context),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(children: [
                  _buildStatsRow(),
                  const SizedBox(height: 24),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                      childAspectRatio: 0.92,
                    ),
                    itemCount: _cards.length,
                    itemBuilder: (_, i) => AnimatedBuilder(
                      animation: _cardAnims[i],
                      builder: (_, child) {
                        final v = _cardAnims[i].value;
                        return Transform.translate(
                          offset: Offset(0, 30 * (1 - v)),
                          child: Opacity(opacity: v.clamp(0, 1), child: child),
                        );
                      },
                      child: _buildCard(_cards[i]),
                    ),
                  ),
                  const SizedBox(height: 20),
                ]),
              ),
            ),
          ]),
        ),
      ]),
    );
  }

  Widget _buildBg() {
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
                Color.lerp(const Color(0xFF0A0E1A), const Color(0xFF0D1628), (t * 2) % 1)!,
                Color.lerp(const Color(0xFF0D1628), const Color(0xFF0A0E1A), (t * 2) % 1)!,
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1A0A2E), Color(0xFF2D0B4E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF7B2FBE).withOpacity(0.4),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back_ios_new_rounded,
                color: Colors.white70, size: 20),
          ),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF7B2FBE).withOpacity(0.3),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.admin_panel_settings_rounded,
                color: Color(0xFFCE93D8), size: 26),
          ),
          const SizedBox(width: 12),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Admin Panel',
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white)),
              Text('College Voting System',
                  style: TextStyle(fontSize: 12, color: Colors.white54)),
            ],
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.green.withOpacity(0.4)),
            ),
            child: const Row(
              children: [
                Icon(Icons.circle, color: Colors.greenAccent, size: 8),
                SizedBox(width: 5),
                Text('Live', style: TextStyle(color: Colors.greenAccent, fontSize: 11)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow() {
    return Row(children: [
      _StatTile(
        label: 'Total Voters',
        icon: Icons.people_rounded,
        color: const Color(0xFF42A5F5),
        stream: FirebaseFirestore.instance
            .collection('voters')
            .snapshots()
            .map((s) => s.docs.length.toString()),
      ),
      const SizedBox(width: 12),
      _StatTile(
        label: 'Candidates',
        icon: Icons.person_pin_rounded,
        color: const Color(0xFFCE93D8),
        stream: FirebaseFirestore.instance
            .collection('candidates')
            .snapshots()
            .map((s) => s.docs.length.toString()),
      ),
      const SizedBox(width: 12),
      _StatTile(
        label: 'Votes Cast',
        icon: Icons.how_to_vote_rounded,
        color: const Color(0xFF66BB6A),
        stream: FirebaseFirestore.instance
            .collection('votes')
            .snapshots()
            .map((s) => s.docs.length.toString()),
      ),
    ]);
  }

  Widget _buildCard(_AdminCard card) {
    return GestureDetector(
      onTap: () {
        Widget screen;
        switch (card.title) {
          case 'Manage Voters':
            screen = const ManageVotersScreen();
            break;
          case 'Manage Candidates':
            screen = const ManageCandidatesScreen();
            break;
          case 'Control Elections':
            screen = const ControlElectionScreen();
            break;
          default:
            screen = const AdminResultsScreen();
        }
        Navigator.push(context,
            MaterialPageRoute(builder: (_) => screen));
      },
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [card.color1, card.color2],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: card.color1.withOpacity(0.4),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(card.icon, color: Colors.white, size: 28),
                  ),
                  if (card.badge != null)
                    StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection(card.badge!)
                          .snapshots(),
                      builder: (_, snap) {
                        final count = snap.data?.docs.length ?? 0;
                        return Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.25),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text('$count',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13)),
                        );
                      },
                    )
                  else
                    const Icon(Icons.arrow_forward_ios_rounded,
                        color: Colors.white54, size: 16),
                ],
              ),
              const Spacer(),
              Text(card.title,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(card.subtitle,
                  style: TextStyle(
                      color: Colors.white.withOpacity(0.75), fontSize: 11)),
            ],
          ),
        ),
      ),
    );
  }
}

class _AdminCard {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color1;
  final Color color2;
  final String? badge;

  const _AdminCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color1,
    required this.color2,
    this.badge,
  });
}

class _StatTile extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final Stream<String> stream;

  const _StatTile({
    required this.label,
    required this.icon,
    required this.color,
    required this.stream,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 6),
            StreamBuilder<String>(
              stream: stream,
              builder: (_, snap) => Text(
                snap.data ?? '...',
                style: TextStyle(
                    color: color,
                    fontSize: 20,
                    fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 2),
            Text(label,
                style: const TextStyle(color: Colors.white54, fontSize: 10),
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// 1. MANAGE VOTERS SCREEN
// ============================================================
class ManageVotersScreen extends StatefulWidget {
  const ManageVotersScreen({Key? key}) : super(key: key);

  @override
  State<ManageVotersScreen> createState() => _ManageVotersScreenState();
}

class _ManageVotersScreenState extends State<ManageVotersScreen> {
  final _fs = FirebaseFirestore.instance;
  String _filter = 'All'; // All / Approved / Pending / Voted

  Stream<QuerySnapshot> get _stream {
    Query q = _fs.collection('voters').orderBy('registeredAt', descending: true);
    if (_filter == 'Approved') q = q.where('isApproved', isEqualTo: true);
    if (_filter == 'Pending') q = q.where('isApproved', isEqualTo: false);
    if (_filter == 'Voted') q = q.where('hasVoted', isEqualTo: true);
    return q.snapshots();
  }

  Future<void> _approve(String id) async {
    await _fs.collection('voters').doc(id).update({'isApproved': true});
    _snack('Voter approved ✅', Colors.green);
  }

  Future<void> _delete(String id) async {
    final ok = await _confirm('Is voter ko delete karna chahte hain?');
    if (!ok) return;
    await _fs.collection('voters').doc(id).delete();
    _snack('Voter deleted 🗑️', Colors.red);
  }

  Future<bool> _confirm(String msg) async {
    return await showDialog<bool>(
          context: context,
          builder: (_) => AlertDialog(
            backgroundColor: const Color(0xFF1A1A2E),
            title: const Text('Confirm', style: TextStyle(color: Colors.white)),
            content: Text(msg, style: const TextStyle(color: Colors.white70)),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Cancel')),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                child: const Text('Delete', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ) ??
        false;
  }

  void _snack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: color,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E1A),
      appBar: _adminAppBar('Manage Voters', const Color(0xFF1565C0)),
      body: Column(
        children: [
          // Filter chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(12),
            child: Row(
              children: ['All', 'Approved', 'Pending', 'Voted'].map((f) {
                final sel = _filter == f;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () => setState(() => _filter = f),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 8),
                      decoration: BoxDecoration(
                        color: sel
                            ? const Color(0xFF1565C0)
                            : Colors.white.withOpacity(0.07),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: sel
                                ? const Color(0xFF42A5F5)
                                : Colors.white24),
                      ),
                      child: Text(f,
                          style: TextStyle(
                              color: sel ? Colors.white : Colors.white60,
                              fontWeight: sel
                                  ? FontWeight.bold
                                  : FontWeight.normal)),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _stream,
              builder: (_, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(
                      child: CircularProgressIndicator(color: Color(0xFF42A5F5)));
                }
                final docs = snap.data?.docs ?? [];
                if (docs.isEmpty) {
                  return _emptyState('Koi voter nahi mila', Icons.people_outline);
                }
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 4),
                  itemCount: docs.length,
                  itemBuilder: (_, i) {
                    final d = docs[i].data() as Map<String, dynamic>;
                    final id = docs[i].id;
                    final approved = d['isApproved'] ?? false;
                    final voted = d['hasVoted'] ?? false;
                    return _VoterTile(
                      name: d['fullName'] ?? 'No Name',
                      regNo: d['registrationNumber'] ?? '-',
                      branch: d['branch'] ?? '-',
                      semester: d['semester'] ?? '-',
                      isApproved: approved,
                      hasVoted: voted,
                      onApprove: approved ? null : () => _approve(id),
                      onDelete: () => _delete(id),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _VoterTile extends StatelessWidget {
  final String name, regNo, branch, semester;
  final bool isApproved, hasVoted;
  final VoidCallback? onApprove;
  final VoidCallback onDelete;

  const _VoterTile({
    required this.name,
    required this.regNo,
    required this.branch,
    required this.semester,
    required this.isApproved,
    required this.hasVoted,
    this.onApprove,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isApproved
              ? Colors.green.withOpacity(0.3)
              : Colors.orange.withOpacity(0.3),
        ),
      ),
      child: Row(children: [
        CircleAvatar(
          radius: 24,
          backgroundColor:
              isApproved ? const Color(0xFF1565C0) : Colors.orange.shade800,
          child: Text(
            name.isNotEmpty ? name[0].toUpperCase() : '?',
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(name,
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14)),
            const SizedBox(height: 2),
            Text('Reg: $regNo  |  Sem $semester',
                style:
                    const TextStyle(color: Colors.white54, fontSize: 11)),
            const SizedBox(height: 2),
            Text(branch,
                style:
                    const TextStyle(color: Colors.white38, fontSize: 11)),
            const SizedBox(height: 6),
            Row(children: [
              _Badge(
                  label: isApproved ? 'Approved' : 'Pending',
                  color: isApproved ? Colors.green : Colors.orange),
              const SizedBox(width: 6),
              if (hasVoted)
                _Badge(label: 'Voted', color: Colors.blue),
            ]),
          ]),
        ),
        Column(children: [
          if (onApprove != null)
            IconButton(
              onPressed: onApprove,
              icon: const Icon(Icons.check_circle_outline_rounded,
                  color: Colors.greenAccent, size: 22),
              tooltip: 'Approve',
            ),
          IconButton(
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline_rounded,
                color: Colors.redAccent, size: 22),
            tooltip: 'Delete',
          ),
        ]),
      ]),
    );
  }
}

// ============================================================
// 2. MANAGE CANDIDATES SCREEN
// ============================================================
class ManageCandidatesScreen extends StatefulWidget {
  const ManageCandidatesScreen({Key? key}) : super(key: key);

  @override
  State<ManageCandidatesScreen> createState() =>
      _ManageCandidatesScreenState();
}

class _ManageCandidatesScreenState extends State<ManageCandidatesScreen> {
  final _fs = FirebaseFirestore.instance;

  void _snack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: color,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ));
  }

  void _showAddDialog([DocumentSnapshot? doc]) {
    final nameCtrl =
        TextEditingController(text: doc?['fullName'] ?? '');
    final rollCtrl =
        TextEditingController(text: doc?['rollNumber'] ?? '');
    final regCtrl =
        TextEditingController(text: doc?['registrationNumber'] ?? '');
    String? sem = doc?['semester']?.toString();
    String? branch = doc?['branch']?.toString();
    final formKey = GlobalKey<FormState>();
    final isEdit = doc != null;

    final semesters = ['1', '2', '3', '4', '5', '6'];
    final branches = [
      'Computer Science & Engineering',
      'Electronics Engineering',
      'Mechanical Engineering',
      'Civil Engineering',
      'Electrical Engineering',
    ];

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(builder: (ctx, setSt) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1A1A2E),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(isEdit ? 'Edit Candidate' : 'Add Candidate',
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.bold)),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                _dialogField(nameCtrl, 'Full Name', Icons.person_outline),
                const SizedBox(height: 12),
                _dialogField(rollCtrl, 'Roll Number', Icons.tag),
                const SizedBox(height: 12),
                _dialogField(regCtrl, 'Registration Number', Icons.badge_outlined),
                const SizedBox(height: 12),
                _dialogDropdown(
                  value: sem,
                  items: semesters,
                  hint: 'Select Semester',
                  onChanged: (v) => setSt(() => sem = v),
                ),
                const SizedBox(height: 12),
                _dialogDropdown(
                  value: branch,
                  items: branches,
                  hint: 'Select Branch',
                  onChanged: (v) => setSt(() => branch = v),
                ),
              ]),
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel',
                    style: TextStyle(color: Colors.white54))),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6A1B9A)),
              onPressed: () async {
                if (nameCtrl.text.isEmpty ||
                    rollCtrl.text.isEmpty ||
                    sem == null ||
                    branch == null) {
                  _snack('Sare fields fill karo', Colors.orange);
                  return;
                }
                final data = {
                  'fullName': nameCtrl.text.trim(),
                  'rollNumber': rollCtrl.text.trim(),
                  'registrationNumber': regCtrl.text.trim(),
                  'semester': sem,
                  'branch': branch,
                };
                if (isEdit) {
                  await _fs
                      .collection('candidates')
                      .doc(doc!.id)
                      .update(data);
                  _snack('Candidate updated ✅', Colors.green);
                } else {
                  await _fs.collection('candidates').add({
                    ...data,
                    'votes': 0,
                    'registeredAt': FieldValue.serverTimestamp(),
                  });
                  _snack('Candidate added ✅', Colors.green);
                }
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: Text(isEdit ? 'Update' : 'Add',
                  style: const TextStyle(color: Colors.white)),
            ),
          ],
        );
      }),
    );
  }

  Future<void> _delete(String id) async {
    await _fs.collection('candidates').doc(id).delete();
    _snack('Candidate deleted 🗑️', Colors.red);
  }

  Widget _dialogField(
      TextEditingController ctrl, String hint, IconData icon) {
    return TextFormField(
      controller: ctrl,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white38),
        prefixIcon: Icon(icon, color: Colors.white38, size: 20),
        filled: true,
        fillColor: Colors.white.withOpacity(0.07),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.15)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.15)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFCE93D8)),
        ),
      ),
    );
  }

  Widget _dialogDropdown({
    required String? value,
    required List<String> items,
    required String hint,
    required void Function(String?) onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      dropdownColor: const Color(0xFF1A1A2E),
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white38),
        filled: true,
        fillColor: Colors.white.withOpacity(0.07),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide:
                BorderSide(color: Colors.white.withOpacity(0.15))),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide:
                BorderSide(color: Colors.white.withOpacity(0.15))),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFCE93D8))),
      ),
      items: items
          .map((e) => DropdownMenuItem(
              value: e,
              child: Text(e, style: const TextStyle(color: Colors.white))))
          .toList(),
      onChanged: onChanged,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E1A),
      appBar: _adminAppBar('Manage Candidates', const Color(0xFF6A1B9A)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddDialog(),
        backgroundColor: const Color(0xFF6A1B9A),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Add Candidate',
            style: TextStyle(color: Colors.white)),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _fs
            .collection('candidates')
            .orderBy('registeredAt', descending: true)
            .snapshots(),
        builder: (_, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(
                child: CircularProgressIndicator(
                    color: Color(0xFFCE93D8)));
          }
          final docs = snap.data?.docs ?? [];
          if (docs.isEmpty) {
            return _emptyState(
                'Koi candidate nahi mila', Icons.person_search_rounded);
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            itemBuilder: (_, i) {
              final d = docs[i].data() as Map<String, dynamic>;
              return _CandidateTile(
                name: d['fullName'] ?? '',
                roll: d['rollNumber'] ?? '',
                semester: d['semester'] ?? '',
                branch: d['branch'] ?? '',
                votes: d['votes'] ?? 0,
                onEdit: () => _showAddDialog(docs[i]),
                onDelete: () => _delete(docs[i].id),
              );
            },
          );
        },
      ),
    );
  }
}

class _CandidateTile extends StatelessWidget {
  final String name, roll, semester, branch;
  final int votes;
  final VoidCallback onEdit, onDelete;

  const _CandidateTile({
    required this.name,
    required this.roll,
    required this.semester,
    required this.branch,
    required this.votes,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF6A1B9A).withOpacity(0.3)),
      ),
      child: Row(children: [
        CircleAvatar(
          radius: 24,
          backgroundColor: const Color(0xFF6A1B9A),
          child: Text(
            name.isNotEmpty ? name[0].toUpperCase() : '?',
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
            Text(name,
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14)),
            const SizedBox(height: 2),
            Text('Roll: $roll  |  Sem $semester',
                style:
                    const TextStyle(color: Colors.white54, fontSize: 11)),
            Text(branch,
                style:
                    const TextStyle(color: Colors.white38, fontSize: 11)),
            const SizedBox(height: 4),
            _Badge(
                label: 'Votes: $votes',
                color: const Color(0xFFCE93D8)),
          ]),
        ),
        IconButton(
          onPressed: onEdit,
          icon: const Icon(Icons.edit_outlined,
              color: Color(0xFFCE93D8), size: 22),
        ),
        IconButton(
          onPressed: onDelete,
          icon: const Icon(Icons.delete_outline_rounded,
              color: Colors.redAccent, size: 22),
        ),
      ]),
    );
  }
}

// ============================================================
// 3. CONTROL ELECTION SCREEN
// ============================================================
class ControlElectionScreen extends StatefulWidget {
  const ControlElectionScreen({Key? key}) : super(key: key);

  @override
  State<ControlElectionScreen> createState() =>
      _ControlElectionScreenState();
}

class _ControlElectionScreenState extends State<ControlElectionScreen>
    with SingleTickerProviderStateMixin {
  final _fs = FirebaseFirestore.instance;
  late AnimationController _pulseCtrl;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1200))
      ..repeat(reverse: true);
    // Create doc if not exists
    _fs
        .collection('votingConfig')
        .doc('settings')
        .set({'isVotingOpen': false, 'showResults': false},
            SetOptions(merge: true));
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  Future<void> _toggle(Map<String, dynamic> data) async {
    await _fs
        .collection('votingConfig')
        .doc('settings')
        .update(data);
  }

  void _snack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: color,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E1A),
      appBar: _adminAppBar('Control Elections', const Color(0xFF1B5E20)),
      body: StreamBuilder<DocumentSnapshot>(
        stream: _fs
            .collection('votingConfig')
            .doc('settings')
            .snapshots(),
        builder: (_, snap) {
          final data = snap.data?.data() as Map<String, dynamic>? ?? {};
          final isVotingOpen = data['isVotingOpen'] ?? false;
          final showResults = data['showResults'] ?? false;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                // Status card
                AnimatedBuilder(
                  animation: _pulseCtrl,
                  builder: (_, child) => Transform.scale(
                    scale: isVotingOpen
                        ? 1.0 + (_pulseCtrl.value * 0.015)
                        : 1.0,
                    child: child,
                  ),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: isVotingOpen
                            ? [
                                const Color(0xFF1B5E20),
                                const Color(0xFF388E3C)
                              ]
                            : [
                                const Color(0xFF4A0404),
                                const Color(0xFF7B0000)
                              ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: (isVotingOpen ? Colors.green : Colors.red)
                              .withOpacity(0.4),
                          blurRadius: 25,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(children: [
                      Icon(
                        isVotingOpen
                            ? Icons.how_to_vote_rounded
                            : Icons.block_rounded,
                        color: Colors.white,
                        size: 64,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        isVotingOpen
                            ? 'Voting is OPEN 🟢'
                            : 'Voting is CLOSED 🔴',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        isVotingOpen
                            ? 'Students ab vote de sakte hain'
                            : 'Voting band hai, koi vote nahi diya ja sakta',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 13,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ]),
                  ),
                ),

                const SizedBox(height: 28),

                // Toggle button
                _CtrlButton(
                  label:
                      isVotingOpen ? 'Stop Voting' : 'Start Voting',
                  icon: isVotingOpen
                      ? Icons.stop_circle_rounded
                      : Icons.play_circle_filled_rounded,
                  color1: isVotingOpen
                      ? const Color(0xFFB71C1C)
                      : const Color(0xFF1B5E20),
                  color2: isVotingOpen
                      ? const Color(0xFFEF5350)
                      : const Color(0xFF66BB6A),
                  onTap: () async {
                    await _toggle({'isVotingOpen': !isVotingOpen});
                    _snack(
                      isVotingOpen
                          ? 'Voting band kar diya gaya ❌'
                          : 'Voting shuru kar diya gaya ✅',
                      isVotingOpen ? Colors.red : Colors.green,
                    );
                  },
                ),

                const SizedBox(height: 16),

                _CtrlButton(
                  label: showResults
                      ? 'Hide Results'
                      : 'Publish Results',
                  icon: showResults
                      ? Icons.visibility_off_rounded
                      : Icons.bar_chart_rounded,
                  color1: showResults
                      ? const Color(0xFF37474F)
                      : const Color(0xFFE65100),
                  color2: showResults
                      ? const Color(0xFF607D8B)
                      : const Color(0xFFFFA726),
                  onTap: () async {
                    await _toggle({'showResults': !showResults});
                    _snack(
                      showResults
                          ? 'Results hide kar diye gaye'
                          : 'Results publish kar diye gaye 📊',
                      showResults ? Colors.grey : Colors.orange,
                    );
                  },
                ),

                const SizedBox(height: 16),

                // Reset votes confirmation
                _CtrlButton(
                  label: 'Reset All Votes',
                  icon: Icons.restore_rounded,
                  color1: const Color(0xFF37474F),
                  color2: const Color(0xFF90A4AE),
                  onTap: () => _showResetDialog(),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showResetDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('⚠️ Reset Votes',
            style: TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold)),
        content: const Text(
            'Kya aap sach mein sare votes reset karna chahte hain?\nYeh action undo nahi ho sakti.',
            style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.pop(context);
              await _resetVotes();
            },
            child: const Text('Reset',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _resetVotes() async {
    // Reset votes collection
    final votesDocs =
        await _fs.collection('votes').get();
    for (var d in votesDocs.docs) {
      await d.reference.delete();
    }
    // Reset hasVoted in voters
    final voterDocs =
        await _fs.collection('voters').get();
    for (var d in voterDocs.docs) {
      await d.reference.update({'hasVoted': false});
    }
    // Reset candidate vote counts
    final candDocs =
        await _fs.collection('candidates').get();
    for (var d in candDocs.docs) {
      await d.reference.update({'votes': 0});
    }
    _snack('Sare votes reset ho gaye ♻️', Colors.orange);
  }
}

class _CtrlButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color1, color2;
  final VoidCallback onTap;

  const _CtrlButton({
    required this.label,
    required this.icon,
    required this.color1,
    required this.color2,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 60,
        decoration: BoxDecoration(
          gradient: LinearGradient(
              colors: [color1, color2],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: color1.withOpacity(0.4),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon, color: Colors.white, size: 24),
          const SizedBox(width: 12),
          Text(label,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold)),
        ]),
      ),
    );
  }
}

// ============================================================
// 4. ADMIN RESULTS SCREEN
// ============================================================
class AdminResultsScreen extends StatefulWidget {
  const AdminResultsScreen({Key? key}) : super(key: key);

  @override
  State<AdminResultsScreen> createState() => _AdminResultsScreenState();
}

class _AdminResultsScreenState extends State<AdminResultsScreen> {
  final _fs = FirebaseFirestore.instance;
  String _selectedSemester = 'All';
  String _selectedBranch = 'All';

  final _branches = [
    'All',
    'Computer Science & Engineering',
    'Electronics Engineering',
    'Mechanical Engineering',
    'Civil Engineering',
    'Electrical Engineering',
  ];
  final _sems = ['All', '1', '2', '3', '4', '5', '6'];

  Stream<QuerySnapshot> get _stream {
    Query q = _fs.collection('candidates');
    if (_selectedBranch != 'All') {
      q = q.where('branch', isEqualTo: _selectedBranch);
    }
    if (_selectedSemester != 'All') {
      q = q.where('semester', isEqualTo: _selectedSemester);
    }
    return q.snapshots();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E1A),
      appBar: _adminAppBar('View Results', const Color(0xFFE65100)),
      body: Column(
        children: [
          // Filters
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(children: [
              Expanded(
                child: _FilterDropdown(
                  value: _selectedSemester,
                  items: _sems,
                  hint: 'Semester',
                  onChanged: (v) =>
                      setState(() => _selectedSemester = v ?? 'All'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: _FilterDropdown(
                  value: _selectedBranch,
                  items: _branches,
                  hint: 'Branch',
                  onChanged: (v) =>
                      setState(() => _selectedBranch = v ?? 'All'),
                ),
              ),
            ]),
          ),

          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _stream,
              builder: (_, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(
                      child: CircularProgressIndicator(
                          color: Color(0xFFFFA726)));
                }
                final docs = snap.data?.docs ?? [];
                if (docs.isEmpty) {
                  return _emptyState(
                      'Koi candidate nahi mila', Icons.bar_chart);
                }

                // Sort by votes descending
                final sorted = [...docs]..sort((a, b) {
                    final av =
                        (a.data() as Map)['votes'] ?? 0;
                    final bv =
                        (b.data() as Map)['votes'] ?? 0;
                    return bv.compareTo(av);
                  });

                final totalVotes = sorted.fold<int>(
                    0,
                    (sum, d) =>
                        sum + ((d.data() as Map)['votes'] as int? ?? 0));

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: sorted.length,
                  itemBuilder: (_, i) {
                    final d =
                        sorted[i].data() as Map<String, dynamic>;
                    final votes = d['votes'] ?? 0;
                    final pct = totalVotes > 0
                        ? (votes / totalVotes * 100)
                        : 0.0;
                    final isWinner = i == 0 && votes > 0;

                    return _ResultTile(
                      rank: i + 1,
                      name: d['fullName'] ?? '',
                      semester: d['semester'] ?? '',
                      branch: d['branch'] ?? '',
                      votes: votes,
                      percentage: pct.toDouble(),
                      isWinner: isWinner,
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ResultTile extends StatelessWidget {
  final int rank, votes;
  final String name, semester, branch;
  final double percentage;
  final bool isWinner;

  const _ResultTile({
    required this.rank,
    required this.name,
    required this.semester,
    required this.branch,
    required this.votes,
    required this.percentage,
    required this.isWinner,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isWinner
            ? Colors.amber.withOpacity(0.1)
            : Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isWinner
              ? Colors.amber.withOpacity(0.5)
              : Colors.white12,
          width: isWinner ? 1.5 : 1,
        ),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          // Rank badge
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isWinner
                  ? Colors.amber
                  : const Color(0xFFE65100).withOpacity(0.7),
            ),
            child: Center(
              child: isWinner
                  ? const Icon(Icons.emoji_events, color: Colors.white, size: 18)
                  : Text('#$rank',
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 13)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              Row(children: [
                Expanded(
                  child: Text(name,
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 15)),
                ),
                if (isWinner)
                  _Badge(label: 'WINNER 🏆', color: Colors.amber),
              ]),
              Text('Sem $semester • $branch',
                  style:
                      const TextStyle(color: Colors.white54, fontSize: 11)),
            ]),
          ),
          Text('$votes\nvotes',
              style: const TextStyle(
                  color: Color(0xFFFFA726),
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  height: 1.2),
              textAlign: TextAlign.center),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: percentage / 100,
                backgroundColor: Colors.white12,
                valueColor: AlwaysStoppedAnimation(
                  isWinner ? Colors.amber : const Color(0xFFFFA726),
                ),
                minHeight: 8,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            '${percentage.toStringAsFixed(1)}%',
            style: TextStyle(
                color: isWinner ? Colors.amber : Colors.white54,
                fontWeight: FontWeight.w600,
                fontSize: 12),
          ),
        ]),
      ]),
    );
  }
}

class _FilterDropdown extends StatelessWidget {
  final String value;
  final List<String> items;
  final String hint;
  final void Function(String?) onChanged;

  const _FilterDropdown({
    required this.value,
    required this.items,
    required this.hint,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.07),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white12),
      ),
      child: DropdownButton<String>(
        value: value,
        dropdownColor: const Color(0xFF1A1A2E),
        underline: const SizedBox.shrink(),
        isExpanded: true,
        style: const TextStyle(color: Colors.white, fontSize: 13),
        items: items
            .map((e) => DropdownMenuItem(
                value: e,
                child: Text(e,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white))))
            .toList(),
        onChanged: onChanged,
      ),
    );
  }
}

// ============================================================
// SHARED HELPERS
// ============================================================

AppBar _adminAppBar(String title, Color color) {
  return AppBar(
    backgroundColor: color.withOpacity(0.85),
    elevation: 0,
    title: Text(title,
        style: const TextStyle(
            color: Colors.white, fontWeight: FontWeight.bold)),
    iconTheme: const IconThemeData(color: Colors.white),
    flexibleSpace: Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color, color.withOpacity(0.6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
    ),
  );
}

Widget _emptyState(String msg, IconData icon) {
  return Center(
    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Icon(icon, size: 70, color: Colors.white12),
      const SizedBox(height: 16),
      Text(msg,
          style: const TextStyle(color: Colors.white38, fontSize: 16)),
    ]),
  );
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color;

  const _Badge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Text(label,
          style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.bold)),
    );
  }
}