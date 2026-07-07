import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// ============================================================
// APP ENTRY
// ============================================================
class VotingSystemApp extends StatelessWidget {
  const VotingSystemApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'College Voting System',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const VotingPage(),
    );
  }
}

// ============================================================
// CANDIDATE MODEL
// ============================================================
class Candidate {
  final String name;
  final String semester;
  final String branch;
  final String docId;
  final int votes;
  final String rollNumber;

  Candidate({
    required this.name,
    required this.semester,
    required this.branch,
    required this.docId,
    this.votes = 0,
    required this.rollNumber,
  });

  factory Candidate.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Candidate(
      name: data['fullName'] ?? '',
      semester: data['semester'] ?? '',
      branch: data['branch'] ?? '',
      docId: doc.id,
      votes: data['votes'] ?? 0,
      rollNumber: data['rollNumber'] ?? '',
    );
  }
}

// ============================================================
// VOTING PAGE
// ============================================================
class VotingPage extends StatefulWidget {
  const VotingPage({Key? key}) : super(key: key);

  @override
  State<VotingPage> createState() => _VotingPageState();
}

class _VotingPageState extends State<VotingPage> with TickerProviderStateMixin {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String selectedSemester = '1';
  bool _isVotingEnabled = true;
  String? _votingMessage;

  final List<String> semesters = ['1', '2', '3', '4', '5', '6'];

  final Map<String, Map<String, dynamic>> branches = {
    'Computer Science & Engineering': {
      'color': const LinearGradient(
        colors: [Color(0xFF5B7EFF), Color(0xFF4A6FFF)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      'icon': Icons.laptop_mac,
    },
    'Electronics Engineering': {
      'color': const LinearGradient(
        colors: [Color(0xFFE74C9C), Color(0xFFD63384)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      'icon': Icons.electrical_services,
    },
    'Civil Engineering': {
      'color': const LinearGradient(
        colors: [Color(0xFFFF7A3D), Color(0xFFFF6B2B)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      'icon': Icons.construction,
    },
    'Mechanical Engineering': {
      'color': const LinearGradient(
        colors: [Color(0xFF546E7A), Color(0xFF455A64)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      'icon': Icons.precision_manufacturing,
    },
    'Electrical Engineering': {
      'color': const LinearGradient(
        colors: [Color(0xFF26A69A), Color(0xFF00897B)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      'icon': Icons.power,
    },
  };

  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    );
    _fadeController.forward();
    _checkVotingTimeControl();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  void _showSnackBar(String message, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  Future<void> _checkVotingTimeControl() async {
    try {
      final configDoc =
          await _firestore.collection('votingConfig').doc('settings').get();
      if (configDoc.exists) {
        final data = configDoc.data()!;
        final votingEndTime = (data['votingEndTime'] as Timestamp?)?.toDate();
        if (votingEndTime != null && DateTime.now().isAfter(votingEndTime)) {
          setState(() {
            _isVotingEnabled = false;
            _votingMessage = 'Voting has ended. Please check results.';
          });
        }
      }
    } catch (e) {
      print('Error checking voting time: $e');
    }
  }

  void onSemesterChanged(String semester) {
    setState(() {
      selectedSemester = semester;
      _fadeController.reset();
      _fadeController.forward();
    });
  }

  void navigateToCandidates(String branch) async {
    if (!_isVotingEnabled) {
      _showSnackBar(
          _votingMessage ?? 'Voting is currently disabled', Colors.orange);
      return;
    }

    try {
      final candidatesSnapshot = await _firestore
          .collection('candidates')
          .where('semester', isEqualTo: selectedSemester)
          .where('branch', isEqualTo: branch)
          .get();

      final candidates = candidatesSnapshot.docs
          .map((doc) => Candidate.fromFirestore(doc))
          .toList();

      if (candidates.isEmpty) {
        _showSnackBar(
            'No candidates found for this semester and branch', Colors.orange);
        return;
      }

      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => CandidatesListPage(
              branch: branch,
              candidates: candidates,
              branchColor: branches[branch]!['color'] as LinearGradient,
              semester: selectedSemester,
              isVotingEnabled: _isVotingEnabled,
            ),
          ),
        );
      }
    } catch (e) {
      _showSnackBar('Error loading candidates: ${e.toString()}', Colors.red);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: const Text(
          'College Voting System',
          style: TextStyle(
            color: Color(0xFF1E293B),
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          if (!_isVotingEnabled)
            Container(
              width: double.infinity,
              color: Colors.orange.shade100,
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: Colors.orange),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _votingMessage ?? 'Voting is disabled',
                      style: const TextStyle(
                          color: Colors.orange, fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
            ),
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: semesters.map((semester) {
                  final isSelected = selectedSemester == semester;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Material(
                      borderRadius: BorderRadius.circular(24),
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () => onSemesterChanged(semester),
                        borderRadius: BorderRadius.circular(24),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 24, vertical: 12),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? const Color(0xFF5B7EFF)
                                : const Color(0xFFE8ECF4),
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: Text(
                            'Sem $semester',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: isSelected
                                  ? Colors.white
                                  : const Color(0xFF64748B),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: branches.length,
                itemBuilder: (context, index) {
                  final branch = branches.keys.elementAt(index);
                  final branchData = branches[branch]!;

                  return TweenAnimationBuilder<double>(
                    duration: Duration(milliseconds: 300 + (index * 100)),
                    tween: Tween(begin: 0.0, end: 1.0),
                    curve: Curves.easeOutBack,
                    builder: (context, value, child) {
                      return Transform.translate(
                        offset: Offset(0, 20 * (1 - value)),
                        child: Opacity(opacity: value, child: child),
                      );
                    },
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        gradient: branchData['color'] as LinearGradient,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () => navigateToCandidates(branch),
                          borderRadius: BorderRadius.circular(20),
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Row(
                              children: [
                                Container(
                                  width: 60,
                                  height: 60,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.3),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Icon(
                                    branchData['icon'] as IconData,
                                    color: Colors.white,
                                    size: 32,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        branch,
                                        style: const TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Tap to view candidates',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Colors.white.withOpacity(0.9),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(Icons.arrow_forward_ios,
                                    color: Colors.white, size: 20),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// CANDIDATES LIST PAGE
// ============================================================
class CandidatesListPage extends StatefulWidget {
  final String branch;
  final List<Candidate> candidates;
  final LinearGradient branchColor;
  final String semester;
  final bool isVotingEnabled;

  const CandidatesListPage({
    Key? key,
    required this.branch,
    required this.candidates,
    required this.branchColor,
    required this.semester,
    required this.isVotingEnabled,
  }) : super(key: key);

  @override
  State<CandidatesListPage> createState() => _CandidatesListPageState();
}

class _CandidatesListPageState extends State<CandidatesListPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  bool _isLoading = false;
  List<Candidate> _candidates = [];

  @override
  void initState() {
    super.initState();
    _candidates = List.from(widget.candidates);
  }

  void _showVotingDialog(Candidate candidate) {
    final nameController = TextEditingController();
    final regController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Container(
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Colors.blue.shade50, Colors.white],
            ),
          ),
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Avatar
                  Container(
                    width: 90,
                    height: 90,
                    decoration: BoxDecoration(
                      gradient: widget.branchColor,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.blue.withOpacity(0.3),
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        candidate.name.isNotEmpty
                            ? candidate.name[0].toUpperCase()
                            : '?',
                        style: const TextStyle(
                          fontSize: 45,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  const Text(
                    'Cast Your Vote',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1F2937),
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Candidate info card
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.blue.shade100),
                    ),
                    child: Column(
                      children: [
                        Text(
                          candidate.name,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1F2937),
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Roll: ${candidate.rollNumber}',
                          style:
                              TextStyle(color: Colors.grey[600], fontSize: 13),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Sem ${candidate.semester} • ${candidate.branch}',
                          style:
                              TextStyle(color: Colors.grey[600], fontSize: 13),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.amber.shade50,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.amber.shade200),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline,
                            color: Colors.amber.shade700, size: 18),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text(
                            'Aapki branch aur semester Firebase se verify hogi. Sirf same branch & semester ke voters vote de sakte hain.',
                            style: TextStyle(fontSize: 12, color: Colors.black87),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Voter Name
                  TextFormField(
                    controller: nameController,
                    style: const TextStyle(fontSize: 15),
                    decoration: InputDecoration(
                      labelText: 'Your Full Name',
                      hintText: 'Enter your full name',
                      prefixIcon:
                          Icon(Icons.person, color: Colors.blue.shade700),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(
                            color: Color(0xFF3B82F6), width: 2),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 16),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty)
                        return 'Please enter your name';
                      if (value.trim().length < 3)
                        return 'Name must be at least 3 characters';
                      return null;
                    },
                  ),

                  const SizedBox(height: 18),

                  // Registration Number
                  TextFormField(
                    controller: regController,
                    style: const TextStyle(fontSize: 15),
                    decoration: InputDecoration(
                      labelText: 'Registration Number',
                      hintText: 'Enter your registration number',
                      prefixIcon:
                          Icon(Icons.badge, color: Colors.blue.shade700),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(
                            color: Color(0xFF3B82F6), width: 2),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 16),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty)
                        return 'Please enter registration number';
                      if (value.trim().length < 5)
                        return 'Invalid registration number';
                      return null;
                    },
                  ),

                  const SizedBox(height: 28),

                  // Buttons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          style: OutlinedButton.styleFrom(
                            padding:
                                const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14)),
                            side: BorderSide(
                                color: Colors.grey.shade400, width: 1.5),
                          ),
                          child: Text(
                            'Cancel',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey.shade700,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () async {
                            if (formKey.currentState!.validate()) {
                              Navigator.pop(context);
                              await _submitVote(
                                candidate,
                                nameController.text.trim(),
                                regController.text.trim(),
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            padding:
                                const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14)),
                            backgroundColor: const Color(0xFF5B7EFF),
                            elevation: 2,
                          ),
                          child: const Text(
                            'Submit Vote',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _submitVote(
      Candidate candidate, String voterName, String regNumber) async {
    try {
      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => const Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF5B7EFF)),
            ),
          ),
        );
      }

      print('>>> STEP 1: Verifying voter from Firebase...');
      final voterQuery = await _firestore
          .collection('voters')
          .where('registrationNumber', isEqualTo: regNumber)
          .get();

      if (voterQuery.docs.isEmpty) {
        if (mounted) Navigator.pop(context);
        _showErrorDialog(
          'Voter Not Found',
          'Registration number "$regNumber" voters list mein registered nahi hai.\n\nKripya apna sahi registration number enter karein.',
        );
        return;
      }

      final voterDoc = voterQuery.docs.first;
      final voterData = voterDoc.data();

      final storedName = (voterData['fullName'] ?? '').toString().toLowerCase().trim();
      final enteredName = voterName.toLowerCase().trim();

      if (storedName != enteredName) {
        if (mounted) Navigator.pop(context);
        _showErrorDialog(
          'Name Mismatch',
          'Aapka naam registration number se match nahi karta.\n\nKripya wohi naam darj karein jo college records mein registered hai.',
        );
        return;
      }
      print('>>> STEP 1 DONE: Voter verified — ${voterData['fullName']}');

      final voterBranch = (voterData['branch'] ?? '').toString().trim();
      final voterSemester = (voterData['semester'] ?? '').toString().trim();

      print('>>> Voter Branch: $voterBranch | Voter Semester: $voterSemester');
      print('>>> Candidate Branch: ${candidate.branch} | Candidate Semester: ${candidate.semester}');

      if (voterBranch != candidate.branch) {
        if (mounted) Navigator.pop(context);
        _showErrorDialog(
          'Branch Mismatch ❌',
          'Aap "${candidate.branch}" branch ke candidate ko vote nahi de sakte.\n\nAapki branch: $voterBranch\nCandidate ki branch: ${candidate.branch}\n\nSirf apni branch ke candidates ko vote dein.',
        );
        return;
      }

      if (voterSemester != candidate.semester) {
        if (mounted) Navigator.pop(context);
        _showErrorDialog(
          'Semester Mismatch ❌',
          'Aap Semester ${candidate.semester} ke candidate ko vote nahi de sakte.\n\nAapka semester: $voterSemester\nCandidate ka semester: ${candidate.semester}\n\nSirf apne semester ke candidates ko vote dein.',
        );
        return;
      }
      print('>>> STEP 2 DONE: Branch & Semester verified ✓');

      print('>>> STEP 3: Checking duplicate vote...');
      final voteCheck = await _firestore
          .collection('votes')
          .where('registrationNumber', isEqualTo: regNumber)
          .get();

      if (voteCheck.docs.isNotEmpty) {
        if (mounted) Navigator.pop(context);
        _showErrorDialog(
          'Already Voted',
          'Is registration number se pehle hi vote diya ja chuka hai.\n\nHar voter sirf ek baar vote de sakta hai.',
        );
        return;
      }
      print('>>> STEP 3 DONE: No duplicate vote found');

      print('>>> STEP 4: Saving vote record...');
      await _firestore.collection('votes').add({
        'voterName': voterName,
        'registrationNumber': regNumber,
        'voterBranch': voterBranch,
        'voterSemester': voterSemester,
        'candidateDocId': candidate.docId,
        'candidateName': candidate.name,
        'candidateRoll': candidate.rollNumber,
        'branch': candidate.branch,
        'semester': candidate.semester,
        'timestamp': FieldValue.serverTimestamp(),
      });
      print('>>> STEP 4 DONE: Vote saved');

      print('>>> STEP 5: Incrementing candidate votes. DocId = ${candidate.docId}');
      await _firestore
          .collection('candidates')
          .doc(candidate.docId)
          .update({'votes': FieldValue.increment(1)});
      print('>>> STEP 5 DONE: Vote count updated');

      if (mounted) Navigator.pop(context);

      _showSuccessDialog(candidate.name);
      _reloadCandidates();
    } catch (e) {
      print('>>> ERROR: $e');
      if (mounted) Navigator.pop(context);
      if (mounted)
        _showErrorDialog('Error', 'Vote submit karne mein error aaya. Dobara try karein.\n\n$e');
    }
  }

  Future<void> _reloadCandidates() async {
    try {
      final candidatesSnapshot = await _firestore
          .collection('candidates')
          .where('semester', isEqualTo: widget.semester)
          .where('branch', isEqualTo: widget.branch)
          .get();

      final updatedCandidates = candidatesSnapshot.docs
          .map((doc) => Candidate.fromFirestore(doc))
          .toList();

      if (mounted) {
        setState(() {
          _candidates = updatedCandidates;
        });
      }
    } catch (e) {
      print('Error reloading candidates: $e');
    }
  }

  void _showSuccessDialog(String candidateName) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Container(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  color: Colors.green.shade500,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.green.withOpacity(0.3),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: const Icon(Icons.check_circle,
                    color: Colors.white, size: 55),
              ),
              const SizedBox(height: 24),
              const Text(
                'Vote Submitted!',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
              const SizedBox(height: 12),
              Text('Your vote for',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey[600], fontSize: 15)),
              const SizedBox(height: 4),
              Text(
                candidateName,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFF1F2937),
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'has been recorded successfully.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey[600], fontSize: 15),
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Text(
                    'Done',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showErrorDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.error_outline, color: Colors.red.shade700),
            const SizedBox(width: 8),
            Expanded(child: Text(title)),
          ],
        ),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK', style: TextStyle(fontSize: 16)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(gradient: widget.branchColor),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Sem ${widget.semester} - ${widget.branch}',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _candidates.length,
              itemBuilder: (context, index) {
                final candidate = _candidates[index];

                return TweenAnimationBuilder<double>(
                  duration: Duration(milliseconds: 300 + (index * 100)),
                  tween: Tween(begin: 0.0, end: 1.0),
                  curve: Curves.easeOutBack,
                  builder: (context, value, child) {
                    return Transform.scale(
                      scale: value,
                      child: Opacity(opacity: value, child: child),
                    );
                  },
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border:
                          Border.all(color: Colors.grey.shade200, width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Container(
                            width: 70,
                            height: 70,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                  color: const Color(0xFF5B7EFF), width: 3),
                              gradient: widget.branchColor,
                            ),
                            child: Center(
                              child: Text(
                                candidate.name.isNotEmpty
                                    ? candidate.name[0].toUpperCase()
                                    : '?',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  candidate.name,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF1E293B),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Roll: ${candidate.rollNumber}',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Color(0xFF64748B),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                // ✅ Votes wali line hata di gayi hai
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          if (widget.isVotingEnabled)
                            ElevatedButton(
                              onPressed: () => _showVotingDialog(candidate),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF5B7EFF),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12)),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 20, vertical: 12),
                                elevation: 0,
                              ),
                              child: const Text(
                                'Vote',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 14),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}