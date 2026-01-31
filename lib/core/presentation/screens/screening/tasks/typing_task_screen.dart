import 'dart:math';
import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';

class TypingTaskScreen extends StatefulWidget {
  const TypingTaskScreen({super.key});

  @override
  State<TypingTaskScreen> createState() => _TypingTaskScreenState();
}

class _TypingTaskScreenState extends State<TypingTaskScreen>
    with TickerProviderStateMixin {
  late AnimationController _monkeyController;
  late ConfettiController _confettiController;

  int currentTask = 1;
  final int totalTasks = 5;
  int starsEarned = 0;
  bool isTaskComplete = false;
  String typedText = '';
  int correctChars = 0;
  int totalChars = 0;

  final List<String> prompts = [
    'CAT',
    'DOG',
    'SUN',
    'MOON',
    'STAR',
  ];

  @override
  void initState() {
    super.initState();

    _monkeyController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _confettiController = ConfettiController(
      duration: const Duration(seconds: 2),
    );
  }

  @override
  void dispose() {
    _monkeyController.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  void _onKeyPress(String key) {
    setState(() {
      typedText += key;
      totalChars++;

      final targetWord = prompts[currentTask - 1];
      if (typedText.length <= targetWord.length &&
          typedText[typedText.length - 1] ==
              targetWord[typedText.length - 1]) {
        correctChars++;
      }

      // Monkey jumps on correct key
      _monkeyController.forward(from: 0);

      // Check if word is complete
      if (typedText.length == targetWord.length) {
        Future.delayed(const Duration(milliseconds: 500), () {
          _completeTask();
        });
      }
    });
  }

  void _onBackspace() {
    if (typedText.isNotEmpty) {
      setState(() {
        typedText = typedText.substring(0, typedText.length - 1);
      });
    }
  }

  void _completeTask() {
    final accuracy = totalChars > 0 ? correctChars / totalChars : 0.0;

    setState(() {
      isTaskComplete = true;
      starsEarned = accuracy > 0.9
          ? 3
          : accuracy > 0.7
              ? 2
              : 1;
    });

    _confettiController.play();

    Future.delayed(const Duration(seconds: 2), () {
      if (currentTask < totalTasks) {
        setState(() {
          currentTask++;
          isTaskComplete = false;
          starsEarned = 0;
          typedText = '';
          correctChars = 0;
          totalChars = 0;
        });
      } else {
        // All tasks complete - return to hub
        final accuracy = totalChars > 0 ? correctChars / totalChars : 0.0;
        Navigator.pop(context, {'status': true, 'score': accuracy});
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF8B5CF6), Color(0xFF6366F1)],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              Column(
                children: [
                  // Header
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.close, color: Colors.white),
                          onPressed: () => Navigator.pop(context, false),
                        ),
                        Expanded(
                          child: Column(
                            children: [
                              const Text(
                                'Typing Task 🐒',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Task $currentTask of $totalTasks',
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 48),
                      ],
                    ),
                  ),

                  // Progress bar
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: currentTask / totalTasks,
                        minHeight: 8,
                        backgroundColor: Colors.white.withOpacity(0.3),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          Color(0xFFFFA07A),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Monkey character
                  if (!isTaskComplete) _buildMonkey(),

                  const SizedBox(height: 24),

                  // Target word
                  if (!isTaskComplete)
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 20),
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.white.withOpacity(0.2),
                            Colors.white.withOpacity(0.1),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.white.withOpacity(0.3)),
                      ),
                      child: Column(
                        children: [
                          const Text(
                            'Type this word:',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.white70,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            prompts[currentTask - 1],
                            style: const TextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              letterSpacing: 4,
                            ),
                          ),
                        ],
                      ),
                    ),

                  const SizedBox(height: 16),

                  // Typed text display
                  if (!isTaskComplete)
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 20),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.white.withOpacity(0.3)),
                      ),
                      child: Text(
                        typedText.isEmpty ? '...' : typedText,
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF4ECDC4),
                          letterSpacing: 4,
                        ),
                      ),
                    ),

                  const Spacer(),

                  // Completion view
                  if (isTaskComplete) _buildCompletionView(),

                  // Keyboard
                  if (!isTaskComplete) _buildKeyboard(),

                  const SizedBox(height: 20),
                ],
              ),

              // Confetti
              Align(
                alignment: Alignment.topCenter,
                child: ConfettiWidget(
                  confettiController: _confettiController,
                  blastDirection: pi / 2,
                  maxBlastForce: 5,
                  minBlastForce: 2,
                  emissionFrequency: 0.05,
                  numberOfParticles: 20,
                  gravity: 0.3,
                  colors: const [
                    Color(0xFFFF6B9D),
                    Color(0xFF4ECDC4),
                    Color(0xFFFFA07A),
                    Color(0xFFFFB88C),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMonkey() {
    return AnimatedBuilder(
      animation: _monkeyController,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, -_monkeyController.value * 20),
          child: Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [Color(0xFFFFA07A), Color(0xFFFFB88C)],
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFFFA07A).withOpacity(0.5),
                  blurRadius: 20,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: const Center(
              child: Text(
                '🐒',
                style: TextStyle(fontSize: 50),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildKeyboard() {
    final rows = [
      ['Q', 'W', 'E', 'R', 'T', 'Y', 'U', 'I', 'O', 'P'],
      ['A', 'S', 'D', 'F', 'G', 'H', 'J', 'K', 'L'],
      ['Z', 'X', 'C', 'V', 'B', 'N', 'M'],
    ];

    return Container(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          ...rows.map((row) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: row
                      .map((key) => _buildKey(key))
                      .toList(),
                ),
              )),
          // Spacebar and backspace row
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildKey('⌫', isBackspace: true, flex: 2),
              const SizedBox(width: 8),
              _buildKey(' ', isSpace: true, flex: 4),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildKey(String key, {bool isBackspace = false, bool isSpace = false, int flex = 1}) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              if (isBackspace) {
                _onBackspace();
              } else {
                _onKeyPress(key);
              }
            },
            borderRadius: BorderRadius.circular(8),
            child: Container(
              height: 50,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.white.withOpacity(0.3),
                    Colors.white.withOpacity(0.2),
                  ],
                ),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.white.withOpacity(0.4)),
              ),
              child: Center(
                child: Text(
                  isSpace ? 'SPACE' : key,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCompletionView() {
    final accuracy = totalChars > 0 ? (correctChars / totalChars * 100).toInt() : 0;

    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.check_circle,
            size: 80,
            color: Color(0xFF4ECDC4),
          ),
          const SizedBox(height: 24),
          const Text(
            'Awesome Typing!',
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Accuracy: $accuracy%',
            style: const TextStyle(
              fontSize: 20,
              color: Colors.white70,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              3,
              (index) => Icon(
                index < starsEarned ? Icons.star : Icons.star_border,
                size: 48,
                color: Colors.amber,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
