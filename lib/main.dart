import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Streak Tracker',
      theme: ThemeData.dark().copyWith(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple, brightness: Brightness.dark),
        useMaterial3: true,
      ),
      home: const PasswordScreen(),
    );
  }
}

class PasswordScreen extends StatefulWidget {
  const PasswordScreen({super.key});

  @override
  State<PasswordScreen> createState() => _PasswordScreenState();
}

class _PasswordScreenState extends State<PasswordScreen> {
  final TextEditingController _controller = TextEditingController();
  String? _errorText;

  void _checkPassword() {
    if (_controller.text == '1234') {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const StreakHomePage()),
      );
    } else {
      setState(() {
        _errorText = 'Incorrect password';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Enter Password')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _controller,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'Password',
                  errorText: _errorText,
                  border: const OutlineInputBorder(),
                ),
                onSubmitted: (_) => _checkPassword(),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _checkPassword,
                child: const Text('Enter'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class StreakHomePage extends StatefulWidget {
  const StreakHomePage({super.key});

  @override
  State<StreakHomePage> createState() => _StreakHomePageState();
}

class _StreakHomePageState extends State<StreakHomePage> {
  int noMasturbationStreak = 0;
  int dailyCodingQuestion = 0;
  int exerciseStreak = 0;

  @override
  void initState() {
    super.initState();
    _loadCounters();
  }

  Future<void> _resetCounter(String key) async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      if (key == 'noMasturbationStreak') {
        noMasturbationStreak = 0;
      } else if (key == 'dailyCodingQuestion') {
        dailyCodingQuestion = 0;
      } else if (key == 'exerciseStreak') {
        exerciseStreak = 0;
      }
    });
    await prefs.setInt(key, 0);
  }

  Future<void> _loadCounters() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      noMasturbationStreak = prefs.getInt('noMasturbationStreak') ?? 0;
      dailyCodingQuestion = prefs.getInt('dailyCodingQuestion') ?? 0;
      exerciseStreak = prefs.getInt('exerciseStreak') ?? 0;
    });
  }

  Future<void> _incrementCounter(String key, int currentValue) async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      if (key == 'noMasturbationStreak') {
        noMasturbationStreak++;
      } else if (key == 'dailyCodingQuestion') {
        dailyCodingQuestion++;
      } else if (key == 'exerciseStreak') {
        exerciseStreak++;
      }
    });
    await prefs.setInt(key, currentValue + 1);
  }

  Widget buildCounter(String title, int count, VoidCallback onIncrement, VoidCallback onReset) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(title, style: Theme.of(context).textTheme.titleLarge),
                ),
                IconButton(
                  onPressed: onReset,
                  tooltip: 'Reset',
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Center(
              child: Text(
                '$count',
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Center(
              child: ElevatedButton.icon(
                onPressed: onIncrement,
                icon: const Icon(Icons.add),
                label: const Text('Increment'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Streak Tracker'),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 20),
        children: [
          buildCounter(
            'No Masturbation Streak',
            noMasturbationStreak,
                () => _incrementCounter('noMasturbationStreak', noMasturbationStreak),
                () => _resetCounter('noMasturbationStreak'),
          ),
          buildCounter(
            'Daily Coding Question',
            dailyCodingQuestion,
                () => _incrementCounter('dailyCodingQuestion', dailyCodingQuestion),
                () => _resetCounter('dailyCodingQuestion'),
          ),
          buildCounter(
            'Exercise Streak',
            exerciseStreak,
                () => _incrementCounter('exerciseStreak', exerciseStreak),
                () => _resetCounter('exerciseStreak'),
          ),
        ],
      ),
    );
  }
}
