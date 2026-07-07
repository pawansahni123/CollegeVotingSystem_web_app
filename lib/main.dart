import 'package:college_voting_system/Frunted_code/Homepage.dart';
import 'package:college_voting_system/Frunted_code/MenHome.dart';
import 'package:college_voting_system/Frunted_code/SingUp.dart';
import 'package:college_voting_system/Frunted_code/Singin.dart';
import 'package:college_voting_system/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase with platform-specific options
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: '🌳 Live Voting Machine 🌲',
      theme: ThemeData(
        // This is the theme of your application.
        
        colorScheme: .fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const AuthWrapper(),
    );
  }
}
