import 'package:flutter/material.dart';
import '../data/history_data.dart';

class HistoryScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Quiz History")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: quizHistory.isEmpty
            ? Center(
                child: Text(
                  "No quiz attempts yet.",
                  style: TextStyle(fontSize: 18, color: Colors.grey),
                ),
              )
            : ListView.separated(
                itemCount: quizHistory.length,
                separatorBuilder: (_, __) => SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final entry = quizHistory[index];
                  return Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Theme.of(context).colorScheme.primary,
                        child: Text("${entry['score']}",
                            style: TextStyle(color: Colors.white)),
                      ),
                      title: Text(
                          "Score: ${entry['score']} / ${entry['total']}"),
                      subtitle: Text(
                          "Percentage: ${entry['percentage']}% - ${entry['message']}"),
                      trailing: Icon(Icons.history),
                    ),
                  );
                },
              ),
      ),
    );
  }
}