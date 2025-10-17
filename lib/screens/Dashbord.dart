import 'package:flutter/material.dart';
import 'package:flutter_application_1/screens/chat_bot_page.dart';
import 'package:flutter_application_1/widgets/chat_experts_page.dart'
    as experts;
import 'package:flutter_application_1/widgets/cycle_tracking_page.dart';
import 'package:flutter_application_1/widgets/health_insights_page.dart'
    as insights;
import 'package:flutter_application_1/widgets/profile_page.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  _DashboardPageState createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _selectedIndex = 0;

  // List of widgets for different tabs
  static final List<Widget> _widgetOptions = <Widget>[
    CycleTrackingPage(), // First tab
    insights.HealthInsightsPage(), // Second tab - Insights Page (Fixed)
    ChatBotPage(), // Third tab - Chat Bot Page
    experts.ChatExpertsPage(), // Fourth tab - Experts Page (Fixed)
    ProfilePage(), // Fifth tab - Profile Page
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _widgetOptions.elementAt(_selectedIndex),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today),
            label: 'Cycle',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.insights),
            label: 'Insights',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.chat),
            label: 'Chat Bot',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.group), // Use appropriate icon for Experts
            label: 'Experts',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.pink,
        unselectedItemColor: Colors.grey,
        onTap: _onItemTapped,
      ),
    );
  }
}
