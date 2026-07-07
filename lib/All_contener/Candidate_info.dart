import 'package:flutter/material.dart';



class CollegeVotingApp extends StatelessWidget {
  const CollegeVotingApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'College Voting System',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue, fontFamily: 'Roboto'),
      home: const CandidateInfoScreen(),
    );
  }
}

class CandidateInfoScreen extends StatefulWidget {
  const CandidateInfoScreen({Key? key}) : super(key: key);

  @override
  State<CandidateInfoScreen> createState() => _CandidateInfoScreenState();
}

class _CandidateInfoScreenState extends State<CandidateInfoScreen>
    with TickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  String selectedSemester = 'Semester 5';
  String? selectedDepartment;
  bool _searchFocused = false;
  late AnimationController _slideController;
  late AnimationController _fadeController;

  final List<String> semesters = [
    'All',
    'Semester 1',
    'Semester 2',
    'Semester 3',
    'Semester 4',
    'Semester 5',
    'Semester 6',
  ];

  final List<Map<String, dynamic>> departments = [
    {
      'name': 'Computer Engineering',
      'icon': '💻',
      'gradient': [Color(0xFF3B82F6), Color(0xFF4F46E5)],
    },
    {
      'name': 'Electronics Engineering',
      'icon': '⚡',
      'gradient': [Color(0xFFA855F7), Color(0xFFEC4899)],
    },
    {
      'name': 'Civil Engineering',
      'icon': '🏗️',
      'gradient': [Color(0xFFF97316), Color(0xFFDC2626)],
    },
    {
      'name': 'Mechanical Engineering',
      'icon': '⚙️',
      'gradient': [Color(0xFF4B5563), Color(0xFF1F2937)],
    },
    {
      'name': 'Electrical Engineering',
      'icon': '🔌',
      'gradient': [Color(0xFFEAB308), Color(0xFFF97316)],
    },
  ];

  final Map<String, List<Map<String, String>>> candidatesData = {
    'Computer Engineering': [
      {
        'name': 'Aarav Sharma',
        'semester': 'Semester 1',
        'section': 'A',
        'roll': 'CS101',
        'photo': '👨‍💻',
      },
      {
        'name': 'Diya Patel',
        'semester': 'Semester 1',
        'section': 'B',
        'roll': 'CS102',
        'photo': '👩‍💻',
      },
      {
        'name': 'Arjun Verma',
        'semester': 'Semester 1',
        'section': 'A',
        'roll': 'CS103',
        'photo': '👨‍💻',
      },
      {
        'name': 'Ishita Singh',
        'semester': 'Semester 2',
        'section': 'A',
        'roll': 'CS201',
        'photo': '👩‍💻',
      },
      {
        'name': 'Kabir Reddy',
        'semester': 'Semester 2',
        'section': 'B',
        'roll': 'CS202',
        'photo': '👨‍💻',
      },
      {
        'name': 'Ananya Joshi',
        'semester': 'Semester 2',
        'section': 'A',
        'roll': 'CS203',
        'photo': '👩‍💻',
      },
      {
        'name': 'Amit Patel',
        'semester': 'Semester 3',
        'section': 'A',
        'roll': 'CS301',
        'photo': '👨‍💻',
      },
      {
        'name': 'Riya Gupta',
        'semester': 'Semester 3',
        'section': 'B',
        'roll': 'CS302',
        'photo': '👩‍💻',
      },
      {
        'name': 'Siddharth Malhotra',
        'semester': 'Semester 3',
        'section': 'A',
        'roll': 'CS303',
        'photo': '👨‍💻',
      },
      {
        'name': 'Pooja Nair',
        'semester': 'Semester 4',
        'section': 'A',
        'roll': 'CS401',
        'photo': '👩‍💻',
      },
      {
        'name': 'Varun Kapoor',
        'semester': 'Semester 4',
        'section': 'B',
        'roll': 'CS402',
        'photo': '👨‍💻',
      },
      {
        'name': 'Meera Desai',
        'semester': 'Semester 4',
        'section': 'A',
        'roll': 'CS403',
        'photo': '👩‍💻',
      },
      {
        'name': 'Rahul Kumar',
        'semester': 'Semester 5',
        'section': 'A',
        'roll': 'CS501',
        'photo': '👨‍💻',
      },
      {
        'name': 'Priya Sharma',
        'semester': 'Semester 5',
        'section': 'B',
        'roll': 'CS502',
        'photo': '👩‍💻',
      },
      {
        'name': 'Karan Mehta',
        'semester': 'Semester 5',
        'section': 'A',
        'roll': 'CS503',
        'photo': '👨‍💻',
      },
      {
        'name': 'Simran Kaur',
        'semester': 'Semester 6',
        'section': 'A',
        'roll': 'CS601',
        'photo': '👩‍💻',
      },
      {
        'name': 'Aditya Rao',
        'semester': 'Semester 6',
        'section': 'B',
        'roll': 'CS602',
        'photo': '👨‍💻',
      },
      {
        'name': 'Tanvi Shah',
        'semester': 'Semester 6',
        'section': 'A',
        'roll': 'CS603',
        'photo': '👩‍💻',
      },
    ],
    'Electronics Engineering': [
      {
        'name': 'Rohan Trivedi',
        'semester': 'Semester 1',
        'section': 'A',
        'roll': 'EC101',
        'photo': '👨‍🔬',
      },
      {
        'name': 'Sakshi Pandey',
        'semester': 'Semester 1',
        'section': 'B',
        'roll': 'EC102',
        'photo': '👩‍🔬',
      },
      {
        'name': 'Nikhil Agarwal',
        'semester': 'Semester 1',
        'section': 'A',
        'roll': 'EC103',
        'photo': '👨‍🔬',
      },
      {
        'name': 'Kavya Iyer',
        'semester': 'Semester 2',
        'section': 'A',
        'roll': 'EC201',
        'photo': '👩‍🔬',
      },
      {
        'name': 'Harsh Chopra',
        'semester': 'Semester 2',
        'section': 'B',
        'roll': 'EC202',
        'photo': '👨‍🔬',
      },
      {
        'name': 'Neha Bansal',
        'semester': 'Semester 2',
        'section': 'A',
        'roll': 'EC203',
        'photo': '👩‍🔬',
      },
      {
        'name': 'Yash Khanna',
        'semester': 'Semester 3',
        'section': 'A',
        'roll': 'EC301',
        'photo': '👨‍🔬',
      },
      {
        'name': 'Palak Saxena',
        'semester': 'Semester 3',
        'section': 'B',
        'roll': 'EC302',
        'photo': '👩‍🔬',
      },
      {
        'name': 'Shubham Jain',
        'semester': 'Semester 3',
        'section': 'A',
        'roll': 'EC303',
        'photo': '👨‍🔬',
      },
      {
        'name': 'Vikram Singh',
        'semester': 'Semester 4',
        'section': 'B',
        'roll': 'EC401',
        'photo': '👨‍🔬',
      },
      {
        'name': 'Divya Menon',
        'semester': 'Semester 4',
        'section': 'A',
        'roll': 'EC402',
        'photo': '👩‍🔬',
      },
      {
        'name': 'Ayush Kumar',
        'semester': 'Semester 4',
        'section': 'B',
        'roll': 'EC403',
        'photo': '👨‍🔬',
      },
      {
        'name': 'Sneha Reddy',
        'semester': 'Semester 5',
        'section': 'A',
        'roll': 'EC501',
        'photo': '👩‍🔬',
      },
      {
        'name': 'Mohit Bansal',
        'semester': 'Semester 5',
        'section': 'B',
        'roll': 'EC502',
        'photo': '👨‍🔬',
      },
      {
        'name': 'Ritika Sinha',
        'semester': 'Semester 5',
        'section': 'A',
        'roll': 'EC503',
        'photo': '👩‍🔬',
      },
      {
        'name': 'Gaurav Mishra',
        'semester': 'Semester 6',
        'section': 'A',
        'roll': 'EC601',
        'photo': '👨‍🔬',
      },
      {
        'name': 'Shreya Yadav',
        'semester': 'Semester 6',
        'section': 'B',
        'roll': 'EC602',
        'photo': '👩‍🔬',
      },
      {
        'name': 'Akash Tiwari',
        'semester': 'Semester 6',
        'section': 'A',
        'roll': 'EC603',
        'photo': '👨‍🔬',
      },
    ],
    'Civil Engineering': [
      {
        'name': 'Manish Kumar',
        'semester': 'Semester 1',
        'section': 'A',
        'roll': 'CV101',
        'photo': '👷‍♂️',
      },
      {
        'name': 'Nisha Chauhan',
        'semester': 'Semester 1',
        'section': 'B',
        'roll': 'CV102',
        'photo': '👷‍♀️',
      },
      {
        'name': 'Rajesh Pillai',
        'semester': 'Semester 1',
        'section': 'A',
        'roll': 'CV103',
        'photo': '👷‍♂️',
      },
      {
        'name': 'Swati Rawat',
        'semester': 'Semester 2',
        'section': 'A',
        'roll': 'CV201',
        'photo': '👷‍♀️',
      },
      {
        'name': 'Vishal Bhatt',
        'semester': 'Semester 2',
        'section': 'B',
        'roll': 'CV202',
        'photo': '👷‍♂️',
      },
      {
        'name': 'Preeti Saxena',
        'semester': 'Semester 2',
        'section': 'A',
        'roll': 'CV203',
        'photo': '👷‍♀️',
      },
      {
        'name': 'Suresh Thakur',
        'semester': 'Semester 3',
        'section': 'A',
        'roll': 'CV301',
        'photo': '👷‍♂️',
      },
      {
        'name': 'Anjali Rao',
        'semester': 'Semester 3',
        'section': 'B',
        'roll': 'CV302',
        'photo': '👷‍♀️',
      },
      {
        'name': 'Deepak Gupta',
        'semester': 'Semester 3',
        'section': 'A',
        'roll': 'CV303',
        'photo': '👷‍♂️',
      },
      {
        'name': 'Priyanka Joshi',
        'semester': 'Semester 4',
        'section': 'A',
        'roll': 'CV401',
        'photo': '👷‍♀️',
      },
      {
        'name': 'Vikas Sharma',
        'semester': 'Semester 4',
        'section': 'B',
        'roll': 'CV402',
        'photo': '👷‍♂️',
      },
      {
        'name': 'Sunita Verma',
        'semester': 'Semester 4',
        'section': 'A',
        'roll': 'CV403',
        'photo': '👷‍♀️',
      },
      {
        'name': 'Anjali Gupta',
        'semester': 'Semester 5',
        'section': 'A',
        'roll': 'CV501',
        'photo': '👷‍♀️',
      },
      {
        'name': 'Manoj Singh',
        'semester': 'Semester 5',
        'section': 'B',
        'roll': 'CV502',
        'photo': '👷‍♂️',
      },
      {
        'name': 'Rekha Nair',
        'semester': 'Semester 5',
        'section': 'A',
        'roll': 'CV503',
        'photo': '👷‍♀️',
      },
      {
        'name': 'Rohan Verma',
        'semester': 'Semester 6',
        'section': 'B',
        'roll': 'CV601',
        'photo': '👷‍♂️',
      },
      {
        'name': 'Geeta Reddy',
        'semester': 'Semester 6',
        'section': 'A',
        'roll': 'CV602',
        'photo': '👷‍♀️',
      },
      {
        'name': 'Sanjay Pandey',
        'semester': 'Semester 6',
        'section': 'B',
        'roll': 'CV603',
        'photo': '👷‍♂️',
      },
    ],
    'Mechanical Engineering': [
      {
        'name': 'Amit Shah',
        'semester': 'Semester 1',
        'section': 'A',
        'roll': 'ME101',
        'photo': '👨‍🔧',
      },
      {
        'name': 'Pooja Singh',
        'semester': 'Semester 1',
        'section': 'B',
        'roll': 'ME102',
        'photo': '👩‍🔧',
      },
      {
        'name': 'Ravi Kumar',
        'semester': 'Semester 1',
        'section': 'A',
        'roll': 'ME103',
        'photo': '👨‍🔧',
      },
      {
        'name': 'Shruti Agarwal',
        'semester': 'Semester 2',
        'section': 'A',
        'roll': 'ME201',
        'photo': '👩‍🔧',
      },
      {
        'name': 'Pankaj Mishra',
        'semester': 'Semester 2',
        'section': 'B',
        'roll': 'ME202',
        'photo': '👨‍🔧',
      },
      {
        'name': 'Megha Patel',
        'semester': 'Semester 2',
        'section': 'A',
        'roll': 'ME203',
        'photo': '👩‍🔧',
      },
      {
        'name': 'Ashok Kumar',
        'semester': 'Semester 3',
        'section': 'A',
        'roll': 'ME301',
        'photo': '👨‍🔧',
      },
      {
        'name': 'Vidya Sharma',
        'semester': 'Semester 3',
        'section': 'B',
        'roll': 'ME302',
        'photo': '👩‍🔧',
      },
      {
        'name': 'Ranjan Desai',
        'semester': 'Semester 3',
        'section': 'A',
        'roll': 'ME303',
        'photo': '👨‍🔧',
      },
      {
        'name': 'Lakshmi Iyer',
        'semester': 'Semester 4',
        'section': 'A',
        'roll': 'ME401',
        'photo': '👩‍🔧',
      },
      {
        'name': 'Sandeep Rao',
        'semester': 'Semester 4',
        'section': 'B',
        'roll': 'ME402',
        'photo': '👨‍🔧',
      },
      {
        'name': 'Nandini Reddy',
        'semester': 'Semester 4',
        'section': 'A',
        'roll': 'ME403',
        'photo': '👩‍🔧',
      },
      {
        'name': 'Deepak Joshi',
        'semester': 'Semester 5',
        'section': 'A',
        'roll': 'ME501',
        'photo': '👨‍🔧',
      },
      {
        'name': 'Kavita Nair',
        'semester': 'Semester 5',
        'section': 'B',
        'roll': 'ME502',
        'photo': '👩‍🔧',
      },
      {
        'name': 'Sunil Chopra',
        'semester': 'Semester 5',
        'section': 'A',
        'roll': 'ME503',
        'photo': '👨‍🔧',
      },
      {
        'name': 'Madhuri Kapoor',
        'semester': 'Semester 6',
        'section': 'A',
        'roll': 'ME601',
        'photo': '👩‍🔧',
      },
      {
        'name': 'Ramesh Verma',
        'semester': 'Semester 6',
        'section': 'B',
        'roll': 'ME602',
        'photo': '👨‍🔧',
      },
      {
        'name': 'Geeta Mehta',
        'semester': 'Semester 6',
        'section': 'A',
        'roll': 'ME603',
        'photo': '👩‍🔧',
      },
    ],
    'Electrical Engineering': [
      {
        'name': 'Krishna Das',
        'semester': 'Semester 1',
        'section': 'A',
        'roll': 'EE101',
        'photo': '👨‍💼',
      },
      {
        'name': 'Anita Bose',
        'semester': 'Semester 1',
        'section': 'B',
        'roll': 'EE102',
        'photo': '👩‍💼',
      },
      {
        'name': 'Suraj Malhotra',
        'semester': 'Semester 1',
        'section': 'A',
        'roll': 'EE103',
        'photo': '👨‍💼',
      },
      {
        'name': 'Sapna Khanna',
        'semester': 'Semester 2',
        'section': 'A',
        'roll': 'EE201',
        'photo': '👩‍💼',
      },
      {
        'name': 'Tarun Pillai',
        'semester': 'Semester 2',
        'section': 'B',
        'roll': 'EE202',
        'photo': '👨‍💼',
      },
      {
        'name': 'Bhavna Joshi',
        'semester': 'Semester 2',
        'section': 'A',
        'roll': 'EE203',
        'photo': '👩‍💼',
      },
      {
        'name': 'Arun Kapoor',
        'semester': 'Semester 3',
        'section': 'A',
        'roll': 'EE301',
        'photo': '👨‍💼',
      },
      {
        'name': 'Sneha Gupta',
        'semester': 'Semester 3',
        'section': 'B',
        'roll': 'EE302',
        'photo': '👩‍💼',
      },
      {
        'name': 'Vivek Sharma',
        'semester': 'Semester 3',
        'section': 'A',
        'roll': 'EE303',
        'photo': '👨‍💼',
      },
      {
        'name': 'Neha Kapoor',
        'semester': 'Semester 4',
        'section': 'A',
        'roll': 'EE401',
        'photo': '👩‍💼',
      },
      {
        'name': 'Ajay Singh',
        'semester': 'Semester 4',
        'section': 'B',
        'roll': 'EE402',
        'photo': '👨‍💼',
      },
      {
        'name': 'Shweta Reddy',
        'semester': 'Semester 4',
        'section': 'A',
        'roll': 'EE403',
        'photo': '👩‍💼',
      },
      {
        'name': 'Sanjay Mehta',
        'semester': 'Semester 5',
        'section': 'A',
        'roll': 'EE501',
        'photo': '👨‍💼',
      },
      {
        'name': 'Priti Nair',
        'semester': 'Semester 5',
        'section': 'B',
        'roll': 'EE502',
        'photo': '👩‍💼',
      },
      {
        'name': 'Alok Kumar',
        'semester': 'Semester 5',
        'section': 'A',
        'roll': 'EE503',
        'photo': '👨‍💼',
      },
      {
        'name': 'Renuka Desai',
        'semester': 'Semester 6',
        'section': 'A',
        'roll': 'EE601',
        'photo': '👩‍💼',
      },
      {
        'name': 'Manish Verma',
        'semester': 'Semester 6',
        'section': 'B',
        'roll': 'EE602',
        'photo': '👨‍💼',
      },
      {
        'name': 'Sunita Patel',
        'semester': 'Semester 6',
        'section': 'A',
        'roll': 'EE603',
        'photo': '👩‍💼',
      },
    ],
  };

  @override
  void initState() {
    super.initState();
    _slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _slideController.forward();
    _fadeController.forward();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _slideController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  List<Map<String, String>> getFilteredCandidates(String deptName) {
    List<Map<String, String>> candidates = candidatesData[deptName] ?? [];

    // Filter by semester
    if (selectedSemester != 'All') {
      candidates = candidates
          .where((c) => c['semester'] == selectedSemester)
          .toList();
    }

    // Filter by search query
    if (_searchController.text.isNotEmpty) {
      candidates = candidates
          .where(
            (c) => c['name']!.toLowerCase().contains(
              _searchController.text.toLowerCase(),
            ),
          )
          .toList();
    }

    return candidates;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: selectedDepartment == null
          ? _buildMainScreen()
          : _buildCandidateListScreen(),
    );
  }

  Widget _buildMainScreen() {
    return SafeArea(
      child: Column(
        children: [
          _buildSearchBar(),
          const SizedBox(height: 16),
          _buildSemesterChips(),
          const SizedBox(height: 20),
          Expanded(child: _buildDepartmentCards()),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return SlideTransition(
      position: Tween<Offset>(begin: const Offset(0, -1), end: Offset.zero)
          .animate(
            CurvedAnimation(
              parent: _slideController,
              curve: Curves.easeOutCubic,
            ),
          ),
      child: FadeTransition(
        opacity: _fadeController,
        child: Container(
          margin: const EdgeInsets.all(16),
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
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: EdgeInsets.symmetric(
              horizontal: 16,
              vertical: _searchFocused ? 14 : 12,
            ),
            child: Row(
              children: [
                const Icon(Icons.search, color: Colors.white, size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onChanged: (value) => setState(() {}),
                    onTap: () => setState(() => _searchFocused = true),
                    onEditingComplete: () =>
                        setState(() => _searchFocused = false),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                    decoration: const InputDecoration(
                      hintText: 'Search Candidate Name...',
                      hintStyle: TextStyle(color: Colors.white70, fontSize: 16),
                      border: InputBorder.none,
                    ),
                  ),
                ),
                const Icon(
                  Icons.qr_code_scanner,
                  color: Colors.white,
                  size: 24,
                ),
                const SizedBox(width: 12),
                GestureDetector(
                  onTap: () {
                    _searchController.clear();
                    setState(() {});
                  },
                  child: const Icon(Icons.close, color: Colors.white, size: 24),
                ),
              ],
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
          final isSelected = selectedSemester == semester;
          return GestureDetector(
            onTap: () {
              setState(() {
                selectedSemester = semester;
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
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
                    : null,
              ),
              child: Center(
                child: Text(
                  semester,
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.grey[800],
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDepartmentCards() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: departments.length,
      itemBuilder: (context, index) {
        return SlideTransition(
          position: Tween<Offset>(begin: const Offset(0, 0.5), end: Offset.zero)
              .animate(
                CurvedAnimation(
                  parent: _slideController,
                  curve: Interval(
                    index * 0.1,
                    0.6 + (index * 0.1),
                    curve: Curves.easeOutCubic,
                  ),
                ),
              ),
          child: FadeTransition(
            opacity: Tween<double>(begin: 0, end: 1).animate(
              CurvedAnimation(
                parent: _fadeController,
                curve: Interval(index * 0.1, 0.6 + (index * 0.1)),
              ),
            ),
            child: _buildDepartmentCard(departments[index]),
          ),
        );
      },
    );
  }

  Widget _buildDepartmentCard(Map<String, dynamic> dept) {
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedDepartment = dept['name'];
        });
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: dept['gradient'],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: dept['gradient'][0].withOpacity(0.3),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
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
                child: Text(dept['icon'], style: const TextStyle(fontSize: 32)),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    dept['name'],
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Tap to view candidates',
                    style: TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.white, size: 28),
          ],
        ),
      ),
    );
  }

  Widget _buildCandidateListScreen() {
    final candidates = getFilteredCandidates(selectedDepartment!);

    return SafeArea(
      child: Column(
        children: [
          _buildCandidateListHeader(),
          const SizedBox(height: 16),
          _buildSemesterChips(),
          const SizedBox(height: 16),
          Expanded(
            child: candidates.isEmpty
                ? _buildEmptyState()
                : _buildCandidateList(candidates),
          ),
        ],
      ),
    );
  }

  Widget _buildCandidateListHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF3B82F6), Color(0xFF4F46E5)],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              setState(() {
                selectedDepartment = null;
              });
            },
            child: const Icon(Icons.arrow_back, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  selectedDepartment!,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  selectedSemester,
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () {
              _searchController.clear();
              setState(() {});
            },
            child: const Icon(Icons.refresh, color: Colors.white, size: 24),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.search_off, size: 80, color: Colors.grey),
          const SizedBox(height: 16),
          Text(
            'No candidates found',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Try changing the semester or search term',
            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  Widget _buildCandidateList(List<Map<String, String>> candidates) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: candidates.length,
      itemBuilder: (context, index) {
        return _buildCandidateCard(candidates[index], index);
      },
    );
  }

  Widget _buildCandidateCard(Map<String, String> candidate, int index) {
    return TweenAnimationBuilder(
      duration: Duration(milliseconds: 300 + (index * 50)),
      tween: Tween<double>(begin: 0, end: 1),
      builder: (context, double value, child) {
        return Transform.scale(
          scale: value,
          child: Opacity(opacity: value, child: child),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            // Avatar
            Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF3B82F6), Color(0xFF4F46E5)],
                ),
                borderRadius: BorderRadius.circular(35),
              ),
              child: Center(
                child: Text(
                  candidate['photo']!,
                  style: const TextStyle(fontSize: 36),
                ),
              ),
            ),
            const SizedBox(width: 16),
            // Candidate Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    candidate['name']!,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1F2937),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    candidate['semester']!,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF3B82F6).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'Section ${candidate['section']}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF3B82F6),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF4F46E5).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          candidate['roll']!,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF4F46E5),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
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

// Candidate Detail Screen (shown when tapping a candidate card)
class CandidateDetailScreen extends StatelessWidget {
  final Map<String, String> candidate;
  final String department;

  const CandidateDetailScreen({
    Key? key,
    required this.candidate,
    required this.department,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    _buildProfileSection(),
                    const SizedBox(height: 24),
                    _buildActionButtons(context),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF3B82F6), Color(0xFF4F46E5)],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: const Icon(Icons.arrow_back, color: Colors.white),
          ),
          const SizedBox(width: 16),
          const Text(
            'Candidate Details',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileSection() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF3B82F6), Color(0xFF4F46E5)],
              ),
              borderRadius: BorderRadius.circular(60),
            ),
            child: Center(
              child: Text(
                candidate['photo']!,
                style: const TextStyle(fontSize: 64),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            candidate['name']!,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            department,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildInfoItem('Semester', candidate['semester']!.split(' ')[1]),
              Container(width: 1, height: 40, color: Colors.grey[300]),
              _buildInfoItem('Section', candidate['section']!),
              Container(width: 1, height: 40, color: Colors.grey[300]),
              _buildInfoItem('Roll No', candidate['roll']!),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFF3B82F6),
          ),
        ),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Column(
      children: [
        _buildButton(
          'Vote for Candidate',
          Icons.how_to_vote,
          const Color(0xFF10B981),
          () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Voted for ${candidate['name']}'),
                backgroundColor: const Color(0xFF10B981),
              ),
            );
          },
        ),
        const SizedBox(height: 16),
        _buildButton(
          'View Manifesto',
          Icons.description,
          const Color(0xFF3B82F6),
          () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Opening manifesto...')),
            );
          },
        ),
      ],
    );
  }

  Widget _buildButton(
    String text,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 24),
            const SizedBox(width: 12),
            Text(
              text,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
