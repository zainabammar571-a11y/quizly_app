import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("About")),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.info_outline, size: 50, color: Theme.of(context).colorScheme.primary),
            SizedBox(height: 20),
            Text("Quizly App",
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text("Version 1.0.0"),
            Divider(height: 32),
            Text("👨‍💻 Developed by:", style: TextStyle(fontSize: 18)),
            SizedBox(height: 10),
            Text("• Obaida Ismail and Zainab Ammar", style: TextStyle(fontSize: 16)),
            SizedBox(height: 20),
            Text(
              "📚 This app helps you test your knowledge in Software Engineering and Computer Science. "
              "Enjoy True/False, MCQ, and Checkbox-style questions with feedback and progress tracking.",
              style: TextStyle(fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}