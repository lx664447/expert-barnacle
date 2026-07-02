import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;

void main() {
  runApp(const MyApp());
}

class Question {
  final String id;
  final String type;
  final String stem;
  final List<String> options;
  final List<String> answer;

  Question({required this.id, required this.type, required this.stem, required this.options, required this.answer});

  factory Question.fromJson(Map<String, dynamic> j) {
    return Question(
      id: j['id'] as String,
      type: j['type'] as String,
      stem: j['stem'] as String,
      options: (j['options'] as List?)?.map((e) => e.toString()).toList() ?? [],
      answer: (j['answer'] as List?)?.map((e) => e.toString()).toList() ?? [],
    );
  }
}

class MyApp extends StatefulWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  List<Question> _questions = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    final s = await rootBundle.loadString('assets/sample_questions.json');
    final m = json.decode(s) as Map<String, dynamic>;
    final list = (m['questions'] as List).map((e) => Question.fromJson(e)).toList();
    setState(() {
      _questions = list;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Expert Barnacle - Starter',
      home: Scaffold(
        appBar: AppBar(title: const Text('Expert Barnacle (starter)')),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : ListView.builder(
                itemCount: _questions.length,
                itemBuilder: (context, i) {
                  final q = _questions[i];
                  return ListTile(
                    title: Text(q.stem),
                    subtitle: Text('类型: ${q.type}'),
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => QuestionPage(question: q))),
                  );
                },
              ),
      ),
    );
  }
}

class QuestionPage extends StatelessWidget {
  final Question question;
  const QuestionPage({Key? key, required this.question}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('题目')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(question.stem, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            if (question.options.isNotEmpty)
              ...question.options.asMap().entries.map((e) => Text('${String.fromCharCode(65 + e.key)}. ${e.value}'))
                .toList()
            else
              const Text('[非选择题]'),
            const SizedBox(height: 24),
            ElevatedButton(onPressed: () => _showAnswer(context), child: const Text('查看标准答案'))
          ],
        ),
      ),
    );
  }

  void _showAnswer(BuildContext context) {
    showDialog(
        context: context,
        builder: (_) => AlertDialog(
              title: const Text('标准答案'),
              content: Text(question.answer.join(', ')),
              actions: [TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('关闭'))],
            ));
  }
}
