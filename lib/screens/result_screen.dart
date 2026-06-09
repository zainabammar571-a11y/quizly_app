import 'package:flutter/material.dart';
import '../data/history_data.dart';
import 'quiz_screen.dart';

class ResultScreen extends StatelessWidget {
  final List<Map<String, dynamic>> questions;
  final List<dynamic> userAnswers;

  ResultScreen({required this.questions, required this.userAnswers}) {
    int correct = 0;
    for (int i = 0; i < questions.length; i++) {
      var q = questions[i];
      var correctAnswer = q['answer'];
      var user = userAnswers[i];

      if (q['type'] == 'checkbox' &&
          user is List &&
          correctAnswer is List) {
        if (Set.from(user).containsAll(correctAnswer) &&
            Set.from(correctAnswer).containsAll(user)) {
          correct++;
        }
      }
      else {
        if (user == correctAnswer) {
          correct++;
        }
      }
    }

    double percentage = (correct / questions.length) * 100;
    String message = percentage >= 90
        ? "Excellent"
        : percentage >= 70
            ? "Good"
            : "Try Again";

    quizHistory.insert(0, {
      'score': correct,
      'total': questions.length,
      'percentage': percentage.toStringAsFixed(1),
      'message': message,
    });

    if (quizHistory.length > 5) quizHistory.removeLast();
  }

  @override
  Widget build(BuildContext context) {
    int correct = 0;
    for (int i = 0; i < questions.length; i++) {
      var q = questions[i];
      var correctAnswer = q['answer'];
      var user = userAnswers[i];

      if (q['type'] == 'checkbox') {
        if (Set.from(user).containsAll(correctAnswer) &&
            Set.from(correctAnswer).containsAll(user)) {
          correct++;
        }
      } else {
        if (user == correctAnswer) {
          correct++;
        }
      }
    }

    double percentage = (correct / questions.length) * 100;
    String message = percentage >= 90
        ? "Excellent"
        : percentage >= 70
            ? "Good"
            : "Try Again";

    return Scaffold(
      appBar: AppBar(title: Text("Results")),
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                Container(
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceVariant,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8)],
                  ),
                  child: Column(
                    children: [
                      Text("Your Score", style: TextStyle(fontSize: 22)),
                      SizedBox(height: 10),
                      Text(
                        "$correct / ${questions.length}",
                        style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 10),
                      Text(
                        "Percentage: ${percentage.toStringAsFixed(1)}%",
                        style: TextStyle(fontSize: 18),
                      ),
                      SizedBox(height: 10),
                      Chip(
                        label: Text(message,
                            style: TextStyle(
                                color: Colors.white, fontWeight: FontWeight.bold)),
                        backgroundColor: percentage >= 90
                            ? Colors.green
                            : percentage >= 70
                                ? Colors.orange
                                : Colors.redAccent,
                      ),
                      SizedBox(height: 20),
                      ElevatedButton.icon(
                        icon: Icon(Icons.replay),
                        onPressed: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(builder: (_) => QuizScreen()),
                          );
                        },
                        label: Text("Restart Quiz"),
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 30),
                Text("Review Answers", style: TextStyle(fontSize: 20)),
                SizedBox(height: 10),
                ...List.generate(questions.length, (i) {
                  var q = questions[i];
                  var user = userAnswers[i];
                  var correctAnswer = q['answer'];

                  bool isCorrect = q['type'] == 'checkbox'
                      ? Set.from(user).containsAll(correctAnswer) &&
                          Set.from(correctAnswer).containsAll(user)
                      : user == correctAnswer;

                  return Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    color: isCorrect ? Colors.green[50] : Colors.red[50],
                    margin: EdgeInsets.symmetric(vertical: 6),
                    child: ListTile(
                      title: Text(q['question'],
                          style: TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Your Answer: ${user.toString()}"),
                          Text("Correct Answer: ${correctAnswer.toString()}"),
                        ],
                      ),
                    ),
                  );
                })
              ],
            ),
          ),
        ),
      ),
    );
  }
}