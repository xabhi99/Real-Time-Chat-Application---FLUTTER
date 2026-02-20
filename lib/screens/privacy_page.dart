import 'package:flutter/material.dart';

class PrivacyPage extends StatelessWidget {
  const PrivacyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Privacy Policy'),
      ),
      body: const SingleChildScrollView(
        padding: EdgeInsets.all(16.0),      
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Privacy Policy',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 20),
            Text(
              'Effective Date: [14-02-2025]',
              style: TextStyle(fontSize: 16),
            ),
            SizedBox(height: 20),
            Text(
              '1. Introduction',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            Text(
              'Welcome to the Minimal Real Time Chat App. Your privacy is important to us, and this Privacy Policy outlines how we collect, use, and protect your personal information. By using our app, you agree to the collection and use of information in accordance with this policy.',
              style: TextStyle(fontSize: 16),
            ),
            SizedBox(height: 20),
            Text(
              '2. Information We Collect',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            Text(
              'Personal Information: When you sign up, we collect personal information such as your name, email address, and profile picture.',
              style: TextStyle(fontSize: 16),
            ),
            Text(
              'Chat Messages: We collect and store the messages you send and receive within the app to facilitate real-time communication.',
              style: TextStyle(fontSize: 16),
            ),
            Text(
              'Usage Data: We may collect information on how the app is accessed and used. This usage data may include information such as your device\'s Internet Protocol (IP) address, browser type, browser version, the pages of our app that you visit, the time and date of your visit, and other diagnostic data.',
              style: TextStyle(fontSize: 16),
            ),
            SizedBox(height: 20),
            Text(
              '3. How We Use Your Information',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            Text(
              'To Provide and Maintain Our Service: We use the information we collect to provide and maintain the app’s functionality, including real-time messaging.',
              style: TextStyle(fontSize: 16),
            ),
            Text(
              'To Improve Our Service: We analyze usage data to improve the app’s performance and user experience.',
              style: TextStyle(fontSize: 16),
            ),
            Text(
              'To Communicate with You: We may use your personal information to send you updates, security alerts, and support messages.',
              style: TextStyle(fontSize: 16),
            ),
            SizedBox(height: 20),
            Text(
              '4. Data Security',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ), 
            SizedBox(height: 10),
            Text(
              'We implement industry-standard security measures to protect your personal information. However, no method of transmission over the internet or electronic storage is 100% secure, and we cannot guarantee its absolute security.',
              style: TextStyle(fontSize: 16),
            ),
            SizedBox(height: 20),
            Text(
              '5. Sharing Your Information',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            Text(
              'We do not sell or share your personal information with third parties, except as required by law or to protect our rights.',
              style: TextStyle(fontSize: 16),
            ),
            SizedBox(height: 20),
            Text(
              '6. Your Rights',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            Text(
              'You have the right to access, update, or delete your personal information. You can do this by contacting our support team at [Insert Contact Information].',
              style: TextStyle(fontSize: 16),
            ),
            SizedBox(height: 20),
            Text(
              '7. Changes to This Privacy Policy',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            Text(
              'We may update our Privacy Policy from time to time. We will notify you of any changes by posting the new Privacy Policy on this page. You are advised to review this Privacy Policy periodically for any changes. Changes to this Privacy Policy are effective when they are posted on this page.',
              style: TextStyle(fontSize: 16),
            ),
            SizedBox(height: 20),
            Text(
              '8. Contact Us',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            Text(
              'If you have any questions about this Privacy Policy, please contact us at: [6299488189]',
              style: TextStyle(fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}
