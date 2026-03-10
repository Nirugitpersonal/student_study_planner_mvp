import 'package:flutter/material.dart';

class TermsPage extends StatelessWidget {
  const TermsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Terms & Conditions')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          Text(
            'Terms & Conditions',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
          ),
          SizedBox(height: 12),
          Text(
            'By using Student Study Planner, you agree to use the app only for lawful and educational purposes. '
            'You are responsible for maintaining account security and for data entered under your account. '
            'The app is provided on an "as is" basis and features may change over time. '
            'For full legal terms before public release, please review docs/TERMS_OF_USE.md in this project and publish a hosted version.',
          ),
        ],
      ),
    );
  }
}
