import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_chat_app/screens/feedback_page.dart';
import 'package:flutter_chat_app/screens/privacy_page.dart';
import 'package:flutter_chat_app/screens/setting_page.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart'; // Animation package
import 'dart:convert'; // For decoding the base64 string

class CustomDrawer extends StatelessWidget {
  const CustomDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(FirebaseAuth.instance.currentUser?.uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text('User not found'));
          }

          final userData = snapshot.data!.data() as Map<String, dynamic>;
          final userName = userData['name'] ?? 'No Name';
          final userEmail = userData['email'] ?? 'No Email';
          final profilePictureBase64 = userData['profilePicture'] ?? '';

          return Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color.fromARGB(255, 23, 30, 104),
                  Color.fromARGB(255, 34, 31, 111),
                  Color.fromARGB(255, 74, 63, 146),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: AnimationLimiter(
              child: Column(
                children: AnimationConfiguration.toStaggeredList(
                  duration: const Duration(milliseconds: 500),
                  childAnimationBuilder: (widget) => SlideAnimation(
                    verticalOffset: 50.0,
                    child: FadeInAnimation(child: widget),
                  ),
                  children: [
                    // User Profile with Floating Effect
                    _buildUserAccountHeader(
                        userName, userEmail, profilePictureBase64),
                    const SizedBox(height: 20),
                    // Drawer Options with Animation
                    _buildDrawerOption(context, Icons.home, 'Home', () {
                      Navigator.pop(context);
                    }),
                    _buildDrawerOption(context, Icons.settings, 'Settings', () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const SettingsPage(),
                        ),
                      );
                    }),
                    _buildDrawerOption(context, Icons.feedback, 'Help/Feedback',
                        () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const FeedbackPage(),
                        ),
                      );
                    }),
                    _buildDrawerOption(context, Icons.help, 'Privacy', () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const PrivacyPage(),
                        ),
                      );
                    }),
                    _buildDrawerOption(context, Icons.logout, 'Logout', () {
                      FirebaseAuth.instance.signOut();
                    }),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // User account header with floating profile picture and smooth animation
  Widget _buildUserAccountHeader(
      String userName, String userEmail, String profilePictureBase64) {
    return Padding(
      padding: const EdgeInsets.only(top: 20.0),
      child: UserAccountsDrawerHeader(
        decoration: BoxDecoration(
          color: Colors.transparent,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.4),
              spreadRadius: 4,
              blurRadius: 15,
              offset: const Offset(0, 5), // Shadow position
            ),
          ],
        ),
        accountName: Padding(
          padding: const EdgeInsets.only(left: 25.0),
          child: Text(
            userName,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: Colors.white,
            ),
          ),
        ),
        accountEmail: Padding(
          padding: const EdgeInsets.only(left: 25.0),
          child: Text(
            userEmail,
            style: const TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 14,
              color: Colors.white70,
            ),
          ),
        ),
        currentAccountPicture: Padding(
          padding: const EdgeInsets.only(left: 15.0),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeInOut,
            transform: Matrix4.translationValues(0.0, -10.0, 0.0),
            child: CircleAvatar(
              radius: 40.0,
              backgroundColor: Colors.grey[200],
              backgroundImage: profilePictureBase64.isNotEmpty
                  ? MemoryImage(base64Decode(profilePictureBase64))
                  : null,
              child: profilePictureBase64.isEmpty
                  ? Text(
                      userName[0].toUpperCase(),
                      style:
                          const TextStyle(fontSize: 30.0, color: Colors.black),
                    )
                  : null,
            ),
          ),
        ),
      ),
    );
  }

  // Drawer options with ripple effect and smooth animations
  Widget _buildDrawerOption(
      BuildContext context, IconData icon, String title, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
      child: Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        elevation: 5,
        child: InkWell(
          onTap: onTap,
          splashColor: Colors.deepPurple.withOpacity(0.5), // Ripple effect
          borderRadius: BorderRadius.circular(15),
          child: ListTile(
            leading: Icon(icon, color: Colors.deepPurple),
            title: Text(
              title,
              style: const TextStyle(color: Colors.black),
            ),
          ),
        ),
      ),
    );
  }
}
