import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../data/question_bank.dart';
import 'result_screen.dart';

class QuizScreen extends StatefulWidget {
  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int currentQuestionIndex = 0;
  List<int> selectedIndexes = [];
  List userAnswers = [];
  Timer? _timer;
  int _timeRemaining = 15;
  Color feedbackColor = Colors.transparent;
  bool showFeedback = false;

  @override
  void initState() {
    super.initState();
    _startNewQuiz();
  }

  void _startNewQuiz() {
    selectedIndexes = _generateRandomIndexes();
    currentQuestionIndex = 0;
    userAnswers.clear();
    _resetTimer();
  }

  List<int> _generateRandomIndexes() {
    final rand = Random();
    final indexes = <int>{};
    while (indexes.length < 10) {
      indexes.add(rand.nextInt(questionBank.length));
    }
    return indexes.toList();
  }

  void _resetTimer() {
    _timer?.cancel();
    setState(() => _timeRemaining = 15);
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      setState(() {
        _timeRemaining--;
      });
      if (_timeRemaining == 0) {
        _submitAnswer(null); // mark as wrong
      }
    });
  }

  void _submitAnswer(dynamic answer) async {
    _timer?.cancel();

    final question = questionBank[selectedIndexes[currentQuestionIndex]];
    bool isCorrect = false;

    if (question['type'] == 'checkbox') {
      if (answer is List) {
        isCorrect = Set.from(answer).containsAll(question['answer']) &&
            Set.from(question['answer']).containsAll(answer);
      }
    } else {
      isCorrect = answer == question['answer'];
    }

    setState(() {
      feedbackColor = isCorrect ? Colors.green : Colors.red;
      showFeedback = true;
    });

    await Future.delayed(Duration(milliseconds: 400));

    setState(() {
      showFeedback = false;
      feedbackColor = Colors.transparent;
      userAnswers.add(answer ?? "No Answer");
    });

    if (currentQuestionIndex < 9) {
      setState(() {
        currentQuestionIndex++;
      });
      _resetTimer();
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ResultScreen(
            questions: selectedIndexes.map((i) => questionBank[i]).toList(),
            userAnswers: userAnswers,
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var question = questionBank[selectedIndexes[currentQuestionIndex]];
    return Scaffold(
      appBar: AppBar(
        title: Text("Question ${currentQuestionIndex + 1} of 10"),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: () {
              setState(() {
                _startNewQuiz();
              });
            },
          )
        ],
      ),
      body: AnimatedContainer(
        duration: Duration(milliseconds: 300),
        color: showFeedback ? feedbackColor.withOpacity(0.2) : Colors.transparent,
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LinearProgressIndicator(
              value: (currentQuestionIndex + 1) / 10,
              minHeight: 10,
              color: Theme.of(context).colorScheme.primary,
            ),
            SizedBox(height: 16),
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6)],
              ),
              child: Text(
                question['question'],
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
              ),
            ),
            SizedBox(height: 20),
            Text("⏱ Time left: $_timeRemaining s",
                style: TextStyle(color: Colors.redAccent, fontSize: 16)),
            SizedBox(height: 20),
            if (question['type'] == 'truefalse') ...[
              _buildOptionButton('True', true),
              _buildOptionButton('False', false),
            ] else if (question['type'] == 'mcq') ...[
              ...(question['options'] as List)
                  .map((opt) => _buildOptionButton(opt, opt))
                  .toList()
            ] else if (question['type'] == 'checkbox') ...[
              CheckboxQuestion(
                options: question['options'],
                onSubmit: _submitAnswer,
              )
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildOptionButton(String label, dynamic answer) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          padding: EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          backgroundColor: Theme.of(context).colorScheme.primaryContainer,
          foregroundColor: Theme.of(context).colorScheme.onPrimaryContainer,
          textStyle: TextStyle(fontSize: 16),
        ),
        onPressed: () => _submitAnswer(answer),
        child: Text(label),
      ),
    );
  }
}

class CheckboxQuestion extends StatefulWidget {
  final List<String> options;
  final Function(List<String>) onSubmit;

  const CheckboxQuestion({required this.options, required this.onSubmit});

  @override
  State<CheckboxQuestion> createState() => _CheckboxQuestionState();
}

class _CheckboxQuestionState extends State<CheckboxQuestion> {
  Set<String> selected = {};

  @override
  void didUpdateWidget(covariant CheckboxQuestion oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Reset selection if question changed
    if (oldWidget.options != widget.options) {
      selected = {};
    }
  }
  Widget build(BuildContext context) {
    return Column(
      children: [
        ...widget.options.map((opt) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: CheckboxListTile(
            dense: true,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(opt),
            value: selected.contains(opt),
            onChanged: (val) {
              setState(() {
                val! ? selected.add(opt) : selected.remove(opt);
              });
            },
          ),
        )),
        SizedBox(height: 12),
        ElevatedButton(
          onPressed: () => widget.onSubmit(selected.toList()),
          style: ElevatedButton.styleFrom(
            padding: EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            backgroundColor: Theme.of(context).colorScheme.primary,
            foregroundColor: Theme.of(context).colorScheme.onPrimary,
          ),
          child: Center(child: Text('Submit', style: TextStyle(fontSize: 16))),
        )

      ],
    );
  }
}