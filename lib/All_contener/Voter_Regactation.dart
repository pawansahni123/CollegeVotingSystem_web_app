import 'dart:ui';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const VoterRegistrationApp());
}

class VoterRegistrationApp extends StatelessWidget {
  const VoterRegistrationApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Voter Registration',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      home: const LockScreen(),
    );
  }
}

// ============================================================
// LOCK SCREEN
// ============================================================

const String _kAppPassword = 'admin123';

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
        duration: const Duration(milliseconds: 900), vsync: this);
    _slideController = AnimationController(
        duration: const Duration(milliseconds: 700), vsync: this);
    _shakeController = AnimationController(
        duration: const Duration(milliseconds: 500), vsync: this);

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: _fadeController, curve: Curves.easeOut));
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

  void _verifyPassword() {
    final entered = _passwordController.text;
    if (entered.isEmpty) {
      _triggerWrongAnimation('Password daalna zaroori hai.');
      return;
    }
    if (entered == _kAppPassword) {
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => const VoterRegistrationScreen(),
          transitionsBuilder: (_, anim, __, child) =>
              FadeTransition(opacity: anim, child: child),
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
    _shakeController.forward(from: 0).then((_) => _shakeController.reverse());
    _passwordController.clear();
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) setState(() { _isWrong = false; _errorMessage = ''; });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(children: [
        const AnimatedGradientBackground(),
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
                    child: GlassmorphicCard(
                      child: Padding(
                        padding: const EdgeInsets.all(36),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 90, height: 90,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  colors: [Colors.blue.shade400, Colors.purple.shade500],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                boxShadow: [BoxShadow(
                                    color: Colors.blue.withOpacity(0.4),
                                    blurRadius: 20, offset: const Offset(0, 8))],
                              ),
                              child: const Icon(Icons.lock_rounded, color: Colors.white, size: 48),
                            ),
                            const SizedBox(height: 28),
                            Text('Secure Access',
                                style: TextStyle(
                                  fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white,
                                  shadows: [Shadow(blurRadius: 10, color: Colors.black.withOpacity(0.3))],
                                )),
                            const SizedBox(height: 8),
                            Text('Voter Registration System',
                                style: TextStyle(fontSize: 14, color: Colors.blue.shade100)),
                            const SizedBox(height: 36),

                            AnimatedBuilder(
                              animation: _shakeController,
                              builder: (_, child) {
                                final sine = math.sin(_shakeController.value * 4 * math.pi);
                                return Transform.translate(offset: Offset(sine * 12, 0), child: child);
                              },
                              child: TextFormField(
                                controller: _passwordController,
                                obscureText: !_isPasswordVisible,
                                style: const TextStyle(color: Colors.white, fontSize: 16),
                                onFieldSubmitted: (_) => _verifyPassword(),
                                decoration: InputDecoration(
                                  labelText: 'Password Enter Karein',
                                  labelStyle: TextStyle(color: _isWrong ? Colors.red.shade300 : Colors.white70),
                                  prefixIcon: Icon(Icons.key_rounded, color: _isWrong ? Colors.red.shade300 : Colors.white70),
                                  suffixIcon: IconButton(
                                    icon: Icon(_isPasswordVisible ? Icons.visibility_off : Icons.visibility, color: Colors.white70),
                                    onPressed: () => setState(() => _isPasswordVisible = !_isPasswordVisible),
                                  ),
                                  filled: true,
                                  fillColor: _isWrong ? Colors.red.withOpacity(0.15) : Colors.white.withOpacity(0.1),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16),
                                      borderSide: BorderSide(color: Colors.white.withOpacity(0.2), width: 2)),
                                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16),
                                      borderSide: BorderSide(color: _isWrong ? Colors.red.shade400 : Colors.white.withOpacity(0.2), width: 2)),
                                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16),
                                      borderSide: BorderSide(color: _isWrong ? Colors.red.shade400 : Colors.blue.shade300, width: 2)),
                                ),
                              ),
                            ),

                            AnimatedSize(
                              duration: const Duration(milliseconds: 300),
                              child: _isWrong
                                  ? Padding(
                                      padding: const EdgeInsets.only(top: 10),
                                      child: Row(children: [
                                        const Icon(Icons.error_outline, color: Colors.redAccent, size: 16),
                                        const SizedBox(width: 6),
                                        Text(_errorMessage, style: const TextStyle(color: Colors.redAccent, fontSize: 13)),
                                      ]),
                                    )
                                  : const SizedBox.shrink(),
                            ),
                            const SizedBox(height: 32),

                            GestureDetector(
                              onTap: _verifyPassword,
                              child: Container(
                                width: double.infinity, height: 58,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(colors: [Colors.blue.shade500, Colors.purple.shade600]),
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [BoxShadow(color: Colors.blue.withOpacity(0.5), blurRadius: 20, offset: const Offset(0, 8))],
                                ),
                                child: const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.lock_open_rounded, color: Colors.white, size: 22),
                                    SizedBox(width: 10),
                                    Text('Unlock', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),
                            Text('🔒  Sirf authorized users ke liye',
                                style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.5))),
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
      ]),
    );
  }
}

// ============================================================
// Candidate Model
// ============================================================
class Candidate {
  final String name;
  final String semester;
  final String branch;
  final String candidateId;
  final int votes;
  final String rollNumber;

  Candidate({
    required this.name,
    required this.semester,
    required this.branch,
    required this.candidateId,
    this.votes = 0,
    required this.rollNumber,
  });

  factory Candidate.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Candidate(
      name: data['fullName'] ?? '',
      semester: data['semester'] ?? '',
      branch: data['branch'] ?? '',
      candidateId: data['candidateId'] ?? doc.id,
      votes: data['votes'] ?? 0,
      rollNumber: data['rollNumber'] ?? '',
    );
  }
}

// ============================================================
// REGISTRATION NUMBER VALIDATOR
//
// Semester 2 + CSE : 1251825001 se 1251825062
// Semester 4 + CSE : 1251824001 se 1251824062
// Semester 6 + CSE : 1251823002 se 1251823062
// Baaki semesters/branches : koi restriction nahi
// ============================================================
String? validateRegistrationNumber({
  required String? value,
  required String? selectedSemester,
  required String? selectedBranch,
}) {
  if (value == null || value.trim().isEmpty) {
    return 'Registration number daalna zaroori hai';
  }

  final isCse = selectedBranch == 'Computer Science & Engineering';

  // Semester 2 + CSE
  if (selectedSemester == 'Semester 2' && isCse) {
    final regNum = int.tryParse(value.trim());
    if (regNum == null) return 'Registration number sirf digits mein hona chahiye\nExample: 1251825045';
    if (regNum < 1251825001 || regNum > 1251825062) {
      return '❌ Invalid Registration Number!\nCSE Semester 2 ke liye sirf\n1251825001 se 1251825062 tak allowed hai.';
    }
  }

  // Semester 4 + CSE
  else if (selectedSemester == 'Semester 4' && isCse) {
    final regNum = int.tryParse(value.trim());
    if (regNum == null) return 'Registration number sirf digits mein hona chahiye\nExample: 1251824045';
    if (regNum < 1251824001 || regNum > 1251824062) {
      return '❌ Invalid Registration Number!\nCSE Semester 4 ke liye sirf\n1251824001 se 1251824062 tak allowed hai.';
    }
  }

  // Semester 6 + CSE
  else if (selectedSemester == 'Semester 6' && isCse) {
    final regNum = int.tryParse(value.trim());
    if (regNum == null) return 'Registration number sirf digits mein hona chahiye\nExample: 1251823045';
    if (regNum < 1251823002 || regNum > 1251823062) {
      return '❌ Invalid Registration Number!\nCSE Semester 6 ke liye sirf\n1251823002 se 1251823062 tak allowed hai.';
    }
  }

  return null;
}

// ============================================================
// VOTER REGISTRATION SCREEN
// ============================================================
class VoterRegistrationScreen extends StatefulWidget {
  const VoterRegistrationScreen({Key? key}) : super(key: key);

  @override
  State<VoterRegistrationScreen> createState() => _VoterRegistrationScreenState();
}

class _VoterRegistrationScreenState extends State<VoterRegistrationScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _rollController = TextEditingController();
  final TextEditingController _regController = TextEditingController();

  String? _selectedSemester;
  String? _selectedBranch;
  bool _isLoading = false;

  final List<String> _semesters = [
    'Semester 1', 'Semester 2', 'Semester 3',
    'Semester 4', 'Semester 5', 'Semester 6',
  ];

  final List<String> _branches = [
    'Computer Science & Engineering',
    'Electronics Engineering',
    'Electrical Engineering',
    'Mechanical Engineering',
    'Civil Engineering',
  ];

  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(duration: const Duration(milliseconds: 800), vsync: this);
    _slideController = AnimationController(duration: const Duration(milliseconds: 600), vsync: this);
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: _fadeController, curve: Curves.easeOut));
    _slideAnimation = Tween<Offset>(begin: const Offset(0, -0.5), end: Offset.zero)
        .animate(CurvedAnimation(parent: _slideController, curve: Curves.easeOut));
    _fadeController.forward();
    _slideController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    _nameController.dispose();
    _rollController.dispose();
    _regController.dispose();
    super.dispose();
  }

  Future<String?> _checkDuplicate() async {
    try {
      final rollQ = await _firestore.collection('voters')
          .where('rollNumber', isEqualTo: _rollController.text.trim()).get();
      if (rollQ.docs.isNotEmpty) return 'Is roll number se pehle hi register ho chuka hai.';

      final regQ = await _firestore.collection('voters')
          .where('registrationNumber', isEqualTo: _regController.text.trim()).get();
      if (regQ.docs.isNotEmpty) return 'Is registration number se pehle hi register ho chuka hai.';

      return null;
    } catch (e) {
      print('Error checking duplicate: $e');
      return null;
    }
  }

  Future<void> _saveToFirebase() async {
    final String semNum = _selectedSemester!.replaceFirst('Semester ', '');
    await _firestore.collection('voters').add({
      'fullName': _nameController.text.trim(),
      'rollNumber': _rollController.text.trim(),
      'registrationNumber': _regController.text.trim(),
      'semester': semNum,
      'branch': _selectedBranch ?? '',
      'hasVoted': false,
      'registeredAt': FieldValue.serverTimestamp(),
    });
  }

  void _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      final duplicateReason = await _checkDuplicate();
      if (duplicateReason != null) {
        setState(() => _isLoading = false);
        if (mounted) _showAlreadyRegisteredDialog(duplicateReason);
      } else {
        await _saveToFirebase();
        setState(() => _isLoading = false);
        if (mounted) _showSuccessDialog();
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) _showErrorDialog('Registration Failed', 'Please try again.\n\nError: $e');
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context, barrierDismissible: false,
      builder: (_) => SuccessDialog(
        onContinue: () {
          Navigator.of(context).pop();
          final semNum = _selectedSemester!.replaceFirst('Semester ', '');
          Navigator.push(context, MaterialPageRoute(
            builder: (_) => CandidateSelectionPage(
              semester: semNum,
              branch: _selectedBranch!,
              voterName: _nameController.text.trim(),
              voterRegNumber: _regController.text.trim(),
            ),
          ));
        },
      ),
    );
  }

  void _showAlreadyRegisteredDialog(String reason) {
    showDialog(
      context: context, barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        backgroundColor: Colors.white,
        title: Column(children: [
          Container(width: 80, height: 80,
              decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.orange.shade500),
              child: const Icon(Icons.warning_rounded, color: Colors.white, size: 50)),
          const SizedBox(height: 16),
          const Text('Registration Rejected!',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black87)),
        ]),
        content: Text(reason, style: TextStyle(fontSize: 16, color: Colors.grey.shade600), textAlign: TextAlign.center),
        actions: [
          Center(child: ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange.shade500, foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            ),
            child: const Text('OK', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          )),
        ],
      ),
    );
  }

  void _showErrorDialog(String title, String message) {
    showDialog(
      context: context, barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        backgroundColor: Colors.white,
        title: Column(children: [
          Container(width: 80, height: 80,
              decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.red.shade500),
              child: const Icon(Icons.error_outline, color: Colors.white, size: 50)),
          const SizedBox(height: 16),
          Text(title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black87), textAlign: TextAlign.center),
        ]),
        content: Text(message, style: TextStyle(fontSize: 15, color: Colors.grey.shade600), textAlign: TextAlign.center),
        actions: [
          Center(child: ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade500, foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            ),
            child: const Text('OK', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          )),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(children: [
        const AnimatedGradientBackground(),
        SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 500),
                  child: GlassmorphicCard(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SlideTransition(
                              position: _slideAnimation,
                              child: Column(children: [
                                Text('Voter Registration',
                                    style: TextStyle(
                                      fontSize: 36, fontWeight: FontWeight.bold, color: Colors.white,
                                      shadows: [Shadow(blurRadius: 10, color: Colors.black.withOpacity(0.3))],
                                    ), textAlign: TextAlign.center),
                                const SizedBox(height: 8),
                                Text('Join the democratic process',
                                    style: TextStyle(fontSize: 14, color: Colors.blue.shade100)),
                              ]),
                            ),
                            const SizedBox(height: 40),

                            AnimatedTextField(
                              controller: _nameController,
                              label: 'Full Name',
                              icon: Icons.person,
                              validator: (v) {
                                if (v == null || v.isEmpty) return 'Name is required';
                                if (v.trim().length < 3) return 'Name must be at least 3 characters';
                                return null;
                              },
                            ),
                            const SizedBox(height: 20),

                            AnimatedTextField(
                              controller: _rollController,
                              label: 'Roll Number',
                              icon: Icons.numbers,
                              validator: (v) {
                                if (v == null || v.isEmpty) return 'Roll number is required';
                                return null;
                              },
                            ),
                            const SizedBox(height: 20),

                            AnimatedTextField(
                              controller: _regController,
                              label: 'Registration Number',
                              icon: Icons.book,
                              keyboardType: TextInputType.number,
                              validator: (v) => validateRegistrationNumber(
                                value: v,
                                selectedSemester: _selectedSemester,
                                selectedBranch: _selectedBranch,
                              ),
                            ),
                            const SizedBox(height: 20),

                            AnimatedDropdown(
                              value: _selectedSemester,
                              items: _semesters,
                              label: 'Select Semester',
                              icon: Icons.calendar_today,
                              onChanged: (v) => setState(() => _selectedSemester = v),
                              validator: (v) {
                                if (v == null) return 'Semester is required';
                                return null;
                              },
                            ),
                            const SizedBox(height: 20),

                            AnimatedDropdown(
                              value: _selectedBranch,
                              items: _branches,
                              label: 'Select Branch',
                              icon: Icons.business,
                              onChanged: (v) => setState(() => _selectedBranch = v),
                              validator: (v) {
                                if (v == null) return 'Branch is required';
                                return null;
                              },
                            ),
                            const SizedBox(height: 32),

                            AnimatedButton(
                              onPressed: _isLoading ? null : _handleSubmit,
                              isLoading: _isLoading,
                              child: const Text('Register',
                                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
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
      ]),
    );
  }
}

// ============================================================
// CANDIDATE SELECTION PAGE
// ============================================================
class CandidateSelectionPage extends StatefulWidget {
  final String semester;
  final String branch;
  final String voterName;
  final String voterRegNumber;

  const CandidateSelectionPage({
    Key? key,
    required this.semester, required this.branch,
    required this.voterName, required this.voterRegNumber,
  }) : super(key: key);

  @override
  State<CandidateSelectionPage> createState() => _CandidateSelectionPageState();
}

class _CandidateSelectionPageState extends State<CandidateSelectionPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  List<Candidate> _candidates = [];
  bool _isLoading = true;
  bool _hasVoted = false;
  String? _votedCandidateName;

  @override
  void initState() { super.initState(); _fetchCandidates(); }

  Future<void> _fetchCandidates() async {
    try {
      final snapshot = await _firestore.collection('candidates')
          .where('semester', isEqualTo: widget.semester)
          .where('branch', isEqualTo: widget.branch).get();
      setState(() {
        _candidates = snapshot.docs.map((d) => Candidate.fromFirestore(d)).toList();
        _isLoading = false;
      });
    } catch (e) {
      print('Error fetching candidates: $e');
      setState(() => _isLoading = false);
    }
  }

  Future<void> _submitVote(Candidate candidate) async {
    try {
      showDialog(context: context, barrierDismissible: false,
          builder: (_) => const Center(child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF5B7EFF)))));

      final voteCheck = await _firestore.collection('votes')
          .where('registrationNumber', isEqualTo: widget.voterRegNumber).get();
      if (voteCheck.docs.isNotEmpty) {
        if (mounted) Navigator.pop(context);
        if (mounted) _showErrorDialog('Already Voted', 'Aapne pehle hi vote de diya hai.');
        return;
      }

      await _firestore.collection('votes').add({
        'voterName': widget.voterName,
        'registrationNumber': widget.voterRegNumber,
        'candidateId': candidate.candidateId,
        'candidateName': candidate.name,
        'candidateRollNumber': candidate.rollNumber,
        'candidateBranch': candidate.branch,
        'candidateSemester': candidate.semester,
        'votedAt': FieldValue.serverTimestamp(),
      });

      await _firestore.collection('candidates').doc(candidate.candidateId)
          .update({'votes': FieldValue.increment(1)});

      final voterDocs = await _firestore.collection('voters')
          .where('registrationNumber', isEqualTo: widget.voterRegNumber).get();
      if (voterDocs.docs.isNotEmpty) {
        await _firestore.collection('voters').doc(voterDocs.docs.first.id)
            .update({'hasVoted': true});
      }

      if (mounted) Navigator.pop(context);
      setState(() { _hasVoted = true; _votedCandidateName = candidate.name; });
      if (mounted) _showVoteSuccessDialog(candidate.name);
      _fetchCandidates();
    } catch (e) {
      print('Error submitting vote: $e');
      if (mounted) Navigator.pop(context);
      if (mounted) _showErrorDialog('Error', 'Vote submit hone mein error aaya. Please try again.');
    }
  }

  void _showVoteSuccessDialog(String name) {
    showDialog(context: context, barrierDismissible: false,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(width: 90, height: 90,
              decoration: BoxDecoration(color: Colors.green.shade500, shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: Colors.green.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 5))]),
              child: const Icon(Icons.check_circle, color: Colors.white, size: 55)),
            const SizedBox(height: 24),
            const Text('Vote Submitted!', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.green)),
            const SizedBox(height: 12),
            Text('Aapka vote "$name" ke liye successfully record ho gaya hai!',
                style: TextStyle(fontSize: 15, color: Colors.grey.shade600), textAlign: TextAlign.center),
            const SizedBox(height: 28),
            SizedBox(width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                child: const Text('Done', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
              )),
          ]),
        ),
      ),
    );
  }

  void _showErrorDialog(String title, String msg) {
    showDialog(context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(children: [Icon(Icons.error_outline, color: Colors.red.shade700), const SizedBox(width: 8), Text(title)]),
        content: Text(msg),
        actions: [TextButton(onPressed: () => Navigator.pop(context),
            child: const Text('OK', style: TextStyle(fontSize: 16)))],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        elevation: 0, backgroundColor: const Color(0xFF5B7EFF),
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context)),
        title: Text('Vote - Sem ${widget.semester}',
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20)),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _candidates.isEmpty
              ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.person_search, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text('Koi candidate nahi mila', style: TextStyle(fontSize: 18, color: Colors.grey)),
                  const SizedBox(height: 8),
                  Text('Is semester aur branch mein abhi candidates registered nahi hain.',
                      style: TextStyle(fontSize: 14, color: Colors.grey.shade500), textAlign: TextAlign.center),
                ]))
              : Column(children: [
                  if (_hasVoted)
                    Container(
                      width: double.infinity, color: Colors.green.shade100, padding: const EdgeInsets.all(12),
                      child: Row(children: [
                        const Icon(Icons.check_circle, color: Colors.green), const SizedBox(width: 8),
                        Expanded(child: Text('Aapne "$_votedCandidateName" ko vote de diya hai. Shukriya!',
                            style: const TextStyle(color: Colors.green, fontWeight: FontWeight.w600))),
                      ]),
                    ),
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _candidates.length,
                      itemBuilder: (_, i) {
                        final c = _candidates[i];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            color: Colors.white, borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: _hasVoted && _votedCandidateName == c.name ? Colors.green : Colors.grey.shade200,
                              width: 2),
                            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 10, offset: const Offset(0, 4))],
                          ),
                          child: Padding(padding: const EdgeInsets.all(16),
                            child: Row(children: [
                              Container(width: 60, height: 60,
                                decoration: const BoxDecoration(shape: BoxShape.circle,
                                  gradient: LinearGradient(colors: [Color(0xFF5B7EFF), Color(0xFF4A6FFF)],
                                      begin: Alignment.topLeft, end: Alignment.bottomRight)),
                                child: Center(child: Text(
                                  c.name.isNotEmpty ? c.name[0].toUpperCase() : '?',
                                  style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)))),
                              const SizedBox(width: 16),
                              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text(c.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                                const SizedBox(height: 4),
                                Text('Roll: ${c.rollNumber}', style: const TextStyle(fontSize: 13, color: Color(0xFF64748B))),
                                const SizedBox(height: 2),
                                Text('Votes: ${c.votes}', style: const TextStyle(fontSize: 12, color: Color(0xFF3B82F6), fontWeight: FontWeight.bold)),
                              ])),
                              if (!_hasVoted)
                                ElevatedButton(
                                  onPressed: () => _submitVote(c),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF5B7EFF), foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12), elevation: 0),
                                  child: const Text('Vote', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)))
                              else if (_votedCandidateName == c.name)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                  decoration: BoxDecoration(color: Colors.green.shade100, borderRadius: BorderRadius.circular(12)),
                                  child: const Row(children: [
                                    Icon(Icons.check, color: Colors.green, size: 18), SizedBox(width: 4),
                                    Text('Voted', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                                  ])),
                            ]),
                          ),
                        );
                      },
                    ),
                  ),
                ]),
    );
  }
}

// ============================================================
// SHARED WIDGETS
// ============================================================

class AnimatedGradientBackground extends StatefulWidget {
  const AnimatedGradientBackground({Key? key}) : super(key: key);
  @override
  State<AnimatedGradientBackground> createState() => _AnimatedGradientBackgroundState();
}

class _AnimatedGradientBackgroundState extends State<AnimatedGradientBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(duration: const Duration(seconds: 6), vsync: this)..repeat();
  }
  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) => Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [
            Color.lerp(Colors.purple.shade600, Colors.blue.shade600, (_ctrl.value * 2) % 1)!,
            Color.lerp(Colors.blue.shade600, Colors.indigo.shade700, (_ctrl.value * 2) % 1)!,
            Color.lerp(Colors.indigo.shade700, Colors.purple.shade600, (_ctrl.value * 2) % 1)!,
          ]),
        ),
        child: Stack(children: [
          Positioned(top: 50, left: 50, child: FloatingBlob(ctrl: _ctrl, color: Colors.pink.shade300.withOpacity(0.3), size: 300, offset: 0)),
          Positioned(top: 100, right: 50, child: FloatingBlob(ctrl: _ctrl, color: Colors.yellow.shade300.withOpacity(0.3), size: 250, offset: 0.33)),
          Positioned(bottom: 100, left: 100, child: FloatingBlob(ctrl: _ctrl, color: Colors.blue.shade300.withOpacity(0.3), size: 280, offset: 0.66)),
        ]),
      ),
    );
  }
}

class FloatingBlob extends StatelessWidget {
  final AnimationController ctrl;
  final Color color;
  final double size, offset;
  const FloatingBlob({Key? key, required this.ctrl, required this.color, required this.size, required this.offset}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: ctrl,
      builder: (_, __) {
        final v = (ctrl.value + offset) % 1;
        return Transform.translate(
          offset: Offset(math.sin(v * 2 * math.pi) * 30, math.cos(v * 2 * math.pi) * 30),
          child: Transform.scale(scale: 0.9 + (math.sin(v * 2 * math.pi) * 0.1),
            child: Container(width: size, height: size,
              decoration: BoxDecoration(shape: BoxShape.circle, color: color,
                boxShadow: [BoxShadow(color: color.withOpacity(0.5), blurRadius: 100, spreadRadius: 20)]))),
        );
      },
    );
  }
}

class GlassmorphicCard extends StatelessWidget {
  final Widget child;
  const GlassmorphicCard({Key? key, required this.child}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
            colors: [Colors.white.withOpacity(0.1), Colors.white.withOpacity(0.05)]),
        border: Border.all(color: Colors.white.withOpacity(0.2), width: 1.5),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 40, spreadRadius: 5)],
      ),
      child: ClipRRect(borderRadius: BorderRadius.circular(30),
        child: BackdropFilter(filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15), child: child)),
    );
  }
}

class AnimatedTextField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;
  final TextInputType? keyboardType;

  const AnimatedTextField({Key? key, required this.controller, required this.label,
      required this.icon, this.validator, this.onChanged, this.keyboardType}) : super(key: key);

  @override
  State<AnimatedTextField> createState() => _AnimatedTextFieldState();
}

class _AnimatedTextFieldState extends State<AnimatedTextField> with SingleTickerProviderStateMixin {
  bool _isFocused = false;
  late AnimationController _shake;
  @override
  void initState() { super.initState(); _shake = AnimationController(duration: const Duration(milliseconds: 500), vsync: this); }
  @override
  void dispose() { _shake.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _shake,
      builder: (_, child) => Transform.translate(offset: Offset(math.sin(_shake.value * 2 * math.pi) * 10, 0), child: child),
      child: Focus(
        onFocusChange: (f) => setState(() => _isFocused = f),
        child: TextFormField(
          controller: widget.controller,
          style: const TextStyle(color: Colors.white),
          keyboardType: widget.keyboardType,
          onChanged: widget.onChanged,
          decoration: InputDecoration(
            labelText: widget.label,
            labelStyle: TextStyle(color: _isFocused ? Colors.blue.shade200 : Colors.white70),
            prefixIcon: Icon(widget.icon, color: _isFocused ? Colors.blue.shade200 : Colors.white70),
            filled: true, fillColor: Colors.white.withOpacity(0.1),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: Colors.white.withOpacity(0.2), width: 2)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: Colors.white.withOpacity(0.2), width: 2)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: Colors.blue.shade300, width: 2)),
            errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: Colors.red, width: 2)),
            focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: Colors.red, width: 2)),
            errorStyle: const TextStyle(color: Colors.redAccent),
          ),
          validator: (v) { final err = widget.validator?.call(v); if (err != null) _shake.forward(from: 0); return err; },
        ),
      ),
    );
  }
}

class AnimatedDropdown extends StatefulWidget {
  final String? value;
  final List<String> items;
  final String label;
  final IconData icon;
  final Function(String?) onChanged;
  final String? Function(String?)? validator;

  const AnimatedDropdown({Key? key, required this.value, required this.items,
      required this.label, required this.icon, required this.onChanged, this.validator}) : super(key: key);

  @override
  State<AnimatedDropdown> createState() => _AnimatedDropdownState();
}

class _AnimatedDropdownState extends State<AnimatedDropdown> with SingleTickerProviderStateMixin {
  bool _isFocused = false;
  late AnimationController _shake;
  @override
  void initState() { super.initState(); _shake = AnimationController(duration: const Duration(milliseconds: 500), vsync: this); }
  @override
  void dispose() { _shake.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _shake,
      builder: (_, child) => Transform.translate(offset: Offset(math.sin(_shake.value * 2 * math.pi) * 10, 0), child: child),
      child: DropdownButtonFormField<String>(
        value: widget.value,
        dropdownColor: Colors.blue.shade900,
        decoration: InputDecoration(
          labelText: widget.label,
          labelStyle: TextStyle(color: _isFocused ? Colors.blue.shade200 : Colors.white70),
          prefixIcon: Icon(widget.icon, color: _isFocused ? Colors.blue.shade200 : Colors.white70),
          filled: true, fillColor: Colors.white.withOpacity(0.1),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: Colors.white.withOpacity(0.2), width: 2)),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: Colors.white.withOpacity(0.2), width: 2)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: Colors.blue.shade300, width: 2)),
          errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: Colors.red, width: 2)),
          focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: Colors.red, width: 2)),
          errorStyle: const TextStyle(color: Colors.redAccent),
        ),
        style: const TextStyle(color: Colors.white),
        icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
        items: widget.items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
        onChanged: widget.onChanged,
        validator: (v) { final err = widget.validator?.call(v); if (err != null) _shake.forward(from: 0); return err; },
      ),
    );
  }
}

class AnimatedButton extends StatefulWidget {
  final VoidCallback? onPressed;
  final Widget child;
  final bool isLoading;
  const AnimatedButton({Key? key, required this.onPressed, required this.child, this.isLoading = false}) : super(key: key);

  @override
  State<AnimatedButton> createState() => _AnimatedButtonState();
}

class _AnimatedButtonState extends State<AnimatedButton> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  @override
  void initState() { super.initState(); _ctrl = AnimationController(duration: const Duration(milliseconds: 200), vsync: this); }
  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _ctrl.forward(),
      onTapUp: (_) { _ctrl.reverse(); widget.onPressed?.call(); },
      onTapCancel: () => _ctrl.reverse(),
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (_, __) => Transform.scale(scale: 1.0 - (_ctrl.value * 0.05),
          child: Container(
            width: double.infinity, height: 60,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: widget.onPressed == null
                  ? [Colors.grey.shade600, Colors.grey.shade700]
                  : [Colors.blue.shade500, Colors.purple.shade600]),
              borderRadius: BorderRadius.circular(15),
              boxShadow: [BoxShadow(
                color: widget.onPressed == null ? Colors.transparent : Colors.blue.withOpacity(0.5),
                blurRadius: 20, offset: const Offset(0, 10))],
            ),
            child: Center(child: widget.isLoading
                ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3))
                : widget.child),
          )),
      ),
    );
  }
}

class SuccessDialog extends StatefulWidget {
  final VoidCallback onContinue;
  const SuccessDialog({Key? key, required this.onContinue}) : super(key: key);
  @override
  State<SuccessDialog> createState() => _SuccessDialogState();
}

class _SuccessDialogState extends State<SuccessDialog> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale, _check;
  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(duration: const Duration(milliseconds: 800), vsync: this);
    _scale = CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut);
    _check = Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(parent: _ctrl, curve: const Interval(0.3, 1.0, curve: Curves.easeOut)));
    _ctrl.forward();
  }
  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scale,
      child: Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(30),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 30, spreadRadius: 5)]),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            AnimatedBuilder(animation: _check,
              builder: (_, __) => Container(width: 100, height: 100,
                decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.green.shade500),
                child: Center(child: Icon(Icons.check, color: Colors.white, size: 60 * _check.value)))),
            const SizedBox(height: 24),
            const Text('Registration Successful!',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.black87), textAlign: TextAlign.center),
            const SizedBox(height: 12),
            Text('Ab aap apna vote cast kar sakte hain.',
                style: TextStyle(fontSize: 16, color: Colors.grey.shade600), textAlign: TextAlign.center),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: widget.onContinue,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue.shade500, foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)), elevation: 5),
              child: const Text('Cast Your Vote →', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
          ]),
        ),
      ),
    );
  }
}