import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import 'appointments_screen.dart';
import 'services_screen.dart';
import 'profile_screen.dart';
import 'admin_screen.dart';
import 'ai_screen.dart';
import 'landing_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthService>(context);
    final isAdmin = auth.isAdmin;

    final screens = [
      const AppointmentsScreen(),
      const ServicesScreen(),
      const AiScreen(),
      const ProfileScreen(),
      if (isAdmin) const AdminScreen(),
    ];

    final tabs = [
      const BottomNavigationBarItem(
        icon: Icon(Icons.calendar_today),
        label: 'Termini',
      ),
      const BottomNavigationBarItem(icon: Icon(Icons.cut), label: 'Usluge'),
      const BottomNavigationBarItem(
        icon: Icon(Icons.auto_awesome),
        label: 'AI',
      ),
      const BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profil'),
      if (isAdmin)
        const BottomNavigationBarItem(
          icon: Icon(Icons.admin_panel_settings),
          label: 'Admin',
        ),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFFAF5FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFF8B4F6B),
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.home),
          onPressed: () => Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const LandingScreen()),
          ),
        ),
        title: Row(
          children: [
            const Icon(Icons.content_cut, size: 22),
            const SizedBox(width: 8),
            const Text(
              'Glamour Salon',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  auth.role == 'Admin' ? '👑 Admin' : '👤 Korisnik',
                  style: const TextStyle(fontSize: 13, color: Colors.white),
                ),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Odjava',
            onPressed: () async {
              await auth.logout();
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const LandingScreen()),
              );
            },
          ),
        ],
      ),
      body: screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        selectedItemColor: const Color(0xFF8B4F6B),
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        elevation: 8,
        items: tabs,
      ),
    );
  }
}
