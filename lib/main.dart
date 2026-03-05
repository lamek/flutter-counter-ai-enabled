import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:google_fonts/google_fonts.dart';

import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // We initialize Firebase here so the app can use Cloud Functions.
  // Note: To make this app work, you must configure Firebase for this project
  // and have a firebase_options.dart file.
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint("Firebase init failed: \$e");
  }
  runApp(const FlashLessonsApp());
}

class FlashLessonsApp extends StatelessWidget {
  const FlashLessonsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Flash-Lessons',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.light,
        ),
        textTheme: GoogleFonts.interTextTheme(Theme.of(context).textTheme),
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.grey[50],
      ),
      home: const FlashLessonsHomePage(),
    );
  }
}

class FlashLessonsHomePage extends StatefulWidget {
  const FlashLessonsHomePage({super.key});

  @override
  State<FlashLessonsHomePage> createState() => _FlashLessonsHomePageState();
}

class _FlashLessonsHomePageState extends State<FlashLessonsHomePage> {
  final List<String> _topics = [
    'Widgets',
    'Null Safety',
    'Async/Await',
    'Final/Const',
    'State',
    'Pubspec',
    'BuildContext',
    'Navigation'
  ];

  final Set<String> _selectedTopics = {};
  bool _isLoading = false;
  String? _lessonText;

  Future<void> _fetchLesson() async {
    if (_selectedTopics.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a topic first.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _lessonText = null;
    });

    try {
      // NOTE: The actual AI logic happens on the server to protect the
      // developer's credentials. The 'getFlutterLesson' function will use
      // the Gemini API key stored securely in Firebase Secrets.
      final HttpsCallable callable =
          FirebaseFunctions.instance.httpsCallable('getFlutterLesson');
      final response = await callable.call(<String, dynamic>{
        'topics': _selectedTopics.toList(),
      });

      setState(() {
        _lessonText = response.data['lesson'] as String?;
      });
    } on FirebaseFunctionsException catch (e) {
      setState(() {
        _lessonText = 'Error fetching lesson: \${e.message}';
      });
    } catch (_) {
      setState(() {
        _lessonText = 'An unexpected error occurred.';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Flutter Flash-Lessons'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        elevation: 2,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Select Topics:',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8.0,
                runSpacing: 4.0,
                children: _topics.map((topic) {
                  final isSelected = _selectedTopics.contains(topic);
                  return FilterChip(
                    label: Text(topic),
                    selected: isSelected,
                    onSelected: (bool selected) {
                      setState(() {
                        if (selected) {
                          _selectedTopics.add(topic);
                        } else {
                          _selectedTopics.remove(topic);
                        }
                      });
                    },
                    selectedColor: Colors.blue.withValues(alpha: 0.2),
                    checkmarkColor: Colors.blue,
                  );
                }).toList(),
              ),
              const SizedBox(height: 32),
              Expanded(
                child: Center(
                  child: Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    color: Colors.white,
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minWidth: double.infinity, minHeight: 150),
                        child: Center(
                          child: _isLoading
                              ? const CircularProgressIndicator()
                              : Text(
                                  _lessonText ?? 'Select topics and tap the sparkles icon to get a pro-tip!',
                                  style: TextStyle(
                                    fontSize: 18,
                                    height: 1.5,
                                    color: _lessonText != null ? Colors.black87 : Colors.black54,
                                    fontStyle: _lessonText != null ? FontStyle.normal : FontStyle.italic,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 80), // Space for FAB
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _isLoading ? null : _fetchLesson,
        icon: const Icon(Icons.auto_awesome),
        label: const Text('Get Lesson'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
    );
  }
}
