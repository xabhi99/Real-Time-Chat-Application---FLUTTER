import 'package:flutter/material.dart';
import 'package:flutter_chat_app/screens/auth/login_screen.dart';
import 'package:lottie/lottie.dart';
import 'package:firebase_auth/firebase_auth.dart';
//import 'login_screen.dart'; // Import your login screen
import 'home_screen.dart';  // Import your home screen

class SplashScreen extends StatefulWidget {
  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Wait for 3 seconds and navigate to either home or login screen
    Future.delayed(const Duration(seconds: 3), () {
      FirebaseAuth.instance.authStateChanges().listen((user) {
        if (user != null) {
          // User is logged in, navigate to HomeScreen
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const HomeScreen()),
          );
        } else {
          // User is not logged in, navigate to LoginScreen
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const LoginScreen()),
          );
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black, // Set a futuristic black background
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Lottie animation for the splash screen
            Lottie.asset(
              'assets/animations/splash_animation.json',
              width: 250,
              height: 250,
            ),
            const SizedBox(height: 20),
            const Text(
              'Lite-Chat',
              style: TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                fontFamily: 'RobotoMono', // Futuristic font
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Connecting you to the Future',
              style: TextStyle(
                fontSize: 16,
                color: Colors.white70,
                fontFamily: 'Roboto',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
