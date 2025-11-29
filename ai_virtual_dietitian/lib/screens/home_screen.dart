import 'package:flutter/material.dart';
import '../widgets/feature_card.dart';
import 'recommendations_screen.dart';
import 'ai_chat_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _cardAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..forward();
    _cardAnim = CurvedAnimation(parent: _controller, curve: Curves.easeInOutBack);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _glassCard({required Widget child}) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 11),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        color: Colors.white.withOpacity(0.60),
        boxShadow: [
          BoxShadow(
            color: Colors.teal.withOpacity(0.11),
            blurRadius: 14,
            offset: const Offset(1, 4),
          ),
        ],
        border: Border.all(color: Colors.teal.shade50, width: 1),
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final userName = "Welcome 👋";

    return Scaffold(
      backgroundColor: Colors.teal.shade50,
      appBar: AppBar(
        title: Text(
          'AI Virtual Dietitian',
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.6),
        ),
        centerTitle: true,
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        elevation: 3,
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.teal,
        label: const Text('Get Started', style: TextStyle(fontSize: 16)),
        icon: const Icon(Icons.rocket_launch_rounded),
        onPressed: () {}, // You can give this an action or remove it!
      ),
      body: FadeTransition(
        opacity: _cardAnim,
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  userName,
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.teal.shade900,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  "Let's achieve your health goals together.",
                  style: TextStyle(
                    fontSize: 17,
                    color: Colors.teal.shade700,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 16),
                Divider(thickness: 1.1, color: Colors.teal.shade100, height: 30),
                _glassCard(
                  child: FeatureCard(
                    icon: Icons.restaurant_menu_rounded,
                    title: 'Diet Recommendations',
                    subtitle: 'Get tailored meal suggestions',
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => RecommendationsScreen())),
                    gradientColors: [Colors.teal, Colors.green],
                  ),
                ),
                _glassCard(
                  child: FeatureCard(
                    icon: Icons.chat_bubble_rounded,
                    title: 'Dietitian AI Chat',
                    subtitle: 'Get instant answers from AI',
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AIChatScreen())),
                    gradientColors: [Colors.orange, Colors.pinkAccent],
                  ),
                ),
                _glassCard(
                  child: FeatureCard(
                    icon: Icons.person,
                    title: 'Profile',
                    subtitle: 'Edit your health info',
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProfileScreen())),
                    gradientColors: [Colors.deepPurple, Colors.blueAccent],
                  ),
                ),
                const SizedBox(height: 22),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
