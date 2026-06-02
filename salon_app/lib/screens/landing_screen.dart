import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import 'login_screen.dart';
import 'register_screen.dart';
import 'services_list_screen.dart';
import 'all_services_screen.dart';
import 'staff_screen.dart';
import 'profile_screen.dart';
import 'ai_screen.dart';

class LandingScreen extends StatefulWidget {
  const LandingScreen({super.key});

  @override
  State<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends State<LandingScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthService>(context);
    final isLoggedIn = auth.isLoggedIn;

    return Scaffold(
      backgroundColor: const Color(0xFFFAF5FF),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            color: const Color(0xFF8B4F6B),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Glamour Salon',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                isLoggedIn
                    ? PopupMenuButton<String>(
                        offset: const Offset(0, 50),
                        child: Row(
                          children: [
                            const CircleAvatar(
                              radius: 18,
                              backgroundColor: Colors.white,
                              child: Icon(
                                Icons.person,
                                color: Color(0xFF8B4F6B),
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(
                              Icons.arrow_drop_down,
                              color: Colors.white,
                            ),
                          ],
                        ),
                        itemBuilder: (context) => [
                          const PopupMenuItem(
                            value: 'profile',
                            child: Row(
                              children: [
                                Icon(Icons.person, color: Color(0xFF8B4F6B)),
                                SizedBox(width: 8),
                                Text('Moj profil'),
                              ],
                            ),
                          ),
                          const PopupMenuItem(
                            value: 'logout',
                            child: Row(
                              children: [
                                Icon(Icons.logout, color: Colors.red),
                                SizedBox(width: 8),
                                Text('Odjava'),
                              ],
                            ),
                          ),
                        ],
                        onSelected: (value) async {
                          if (value == 'profile') {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const ProfileScreen(),
                              ),
                            );
                          } else if (value == 'logout') {
                            await auth.logout();
                            setState(() {});
                          }
                        },
                      )
                    : TextButton(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const LoginScreen(),
                          ),
                        ),
                        child: const Text(
                          'Prijava',
                          style: TextStyle(color: Colors.white, fontSize: 16),
                        ),
                      ),
              ],
            ),
          ),
          Expanded(
            child: Row(
              children: [
                Container(
                  width: 220,
                  color: Colors.white,
                  child: Column(
                    children: [
                      const SizedBox(height: 16),
                      _SidebarItem(
                        Icons.home,
                        'Početna',
                        0,
                        _selectedIndex,
                        (i) => setState(() => _selectedIndex = i),
                      ),
                      _SidebarItem(Icons.spa, 'Usluge', 1, _selectedIndex, (i) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const AllServicesScreen(),
                          ),
                        );
                      }),
                      _SidebarItem(
                        Icons.people,
                        'Naši stručnjaci',
                        2,
                        _selectedIndex,
                        (i) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const StaffScreen(),
                            ),
                          );
                        },
                      ),
                      _SidebarItem(
                        Icons.auto_awesome,
                        'AI Asistent',
                        3,
                        _selectedIndex,
                        (i) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => Scaffold(
                                appBar: AppBar(
                                  backgroundColor: const Color(0xFF8B4F6B),
                                  foregroundColor: Colors.white,
                                  title: const Text('AI Asistent'),
                                ),
                                backgroundColor: const Color(0xFFFAF5FF),
                                body: const AiScreen(),
                              ),
                            ),
                          );
                        },
                      ),
                      isLoggedIn
                          ? _SidebarItem(
                              Icons.person,
                              'Moj profil',
                              4,
                              _selectedIndex,
                              (i) {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const ProfileScreen(),
                                  ),
                                );
                              },
                            )
                          : _SidebarItem(
                              Icons.login,
                              'Prijava',
                              4,
                              _selectedIndex,
                              (i) {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const LoginScreen(),
                                  ),
                                );
                              },
                            ),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            vertical: 60,
                            horizontal: 40,
                          ),
                          color: const Color(0xFFD4A0B0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              const Text(
                                'Vaš salon ljepote',
                                style: TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Naručite se online, brzo i jednostavno',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 24),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  OutlinedButton.icon(
                                    onPressed: () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => isLoggedIn
                                            ? const AllServicesScreen()
                                            : const LoginScreen(),
                                      ),
                                    ),
                                    icon: const Icon(
                                      Icons.calendar_today,
                                      color: Colors.white,
                                    ),
                                    label: const Text(
                                      'Naruči termin',
                                      style: TextStyle(color: Colors.white),
                                    ),
                                    style: OutlinedButton.styleFrom(
                                      side: const BorderSide(
                                        color: Colors.white,
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 20,
                                        vertical: 12,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  if (!isLoggedIn)
                                    ElevatedButton(
                                      onPressed: () => Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              const RegisterScreen(),
                                        ),
                                      ),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(
                                          0xFF8B4F6B,
                                        ),
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 20,
                                          vertical: 12,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                      ),
                                      child: const Text('Registracija'),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Kategorije usluga',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  _CategoryCard(
                                    Icons.content_cut,
                                    'Frizura',
                                    '4 usluge',
                                  ),
                                  const SizedBox(width: 12),
                                  _CategoryCard(
                                    Icons.color_lens,
                                    'Bojanje',
                                    '3 usluge',
                                  ),
                                  const SizedBox(width: 12),
                                  _CategoryCard(
                                    Icons.back_hand,
                                    'Manikura',
                                    '1 usluga',
                                  ),
                                  const SizedBox(width: 12),
                                  _CategoryCard(
                                    Icons.spa,
                                    'Pedikura',
                                    '2 usluge',
                                  ),
                                  const SizedBox(width: 12),
                                  _CategoryCard(
                                    Icons.face_retouching_natural,
                                    'Tretmani lica',
                                    '2 usluge',
                                  ),
                                  const SizedBox(width: 12),
                                  _CategoryCard(
                                    Icons.self_improvement,
                                    'Masaža',
                                    '2 usluge',
                                  ),
                                ],
                              ),
                              const SizedBox(height: 24),
                              Row(
                                children: [
                                  _StatCard(Icons.star, '5★', 'Ocjena'),
                                  const SizedBox(width: 16),
                                  _StatCard(
                                    Icons.people,
                                    '500+',
                                    'Zadovoljnih klijenata',
                                  ),
                                  const SizedBox(width: 16),
                                  _StatCard(
                                    Icons.calendar_today,
                                    '10+',
                                    'Godina iskustva',
                                  ),
                                ],
                              ),
                              const SizedBox(height: 24),
                              const Text(
                                'Radno vrijeme',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.grey.withValues(alpha: 0.1),
                                      blurRadius: 10,
                                    ),
                                  ],
                                ),
                                child: Column(
                                  children: [
                                    _WorkRow(
                                      'Ponedjeljak - Petak',
                                      '09:00 - 20:00',
                                      true,
                                    ),
                                    const Divider(),
                                    _WorkRow('Subota', '09:00 - 17:00', true),
                                    const Divider(),
                                    _WorkRow('Nedjelja', 'Zatvoreno', false),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 24),
                              const Text(
                                'Kontakt',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.grey.withValues(alpha: 0.1),
                                      blurRadius: 10,
                                    ),
                                  ],
                                ),
                                child: Column(
                                  children: [
                                    _ContactRow(Icons.phone, '+387 33 123 456'),
                                    const SizedBox(height: 12),
                                    _ContactRow(
                                      Icons.location_on,
                                      'Ulica Salona 1, Sarajevo',
                                    ),
                                    const SizedBox(height: 12),
                                    _ContactRow(
                                      Icons.email,
                                      'info@salonglamour.ba',
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _WorkRow(String day, String hours, bool isOpen) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(day, style: const TextStyle(fontSize: 15)),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: isOpen
                ? const Color(0xFF8B4F6B).withValues(alpha: 0.1)
                : Colors.red.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            hours,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isOpen ? const Color(0xFF8B4F6B) : Colors.red,
            ),
          ),
        ),
      ],
    );
  }

  Widget _ContactRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF8B4F6B), size: 20),
        const SizedBox(width: 12),
        Text(text, style: const TextStyle(fontSize: 15)),
      ],
    );
  }

  Widget _CategoryCard(IconData icon, String title, String count) {
    return Expanded(
      child: GestureDetector(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ServicesListScreen(category: title),
          ),
        ),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: const Color(0xFF8B4F6B).withValues(alpha: 0.2),
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF8B4F6B).withValues(alpha: 0.1),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF8B4F6B).withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: const Color(0xFF8B4F6B), size: 30),
              ),
              const SizedBox(height: 10),
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                count,
                style: TextStyle(color: Colors.grey.shade500, fontSize: 11),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF8B4F6B).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Pogledaj',
                  style: TextStyle(
                    color: Color(0xFF8B4F6B),
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _StatCard(IconData icon, String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFFEDD5E0),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, color: const Color(0xFF8B4F6B), size: 28),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF8B4F6B),
              ),
            ),
            Text(
              label,
              style: const TextStyle(color: Colors.black54, fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final int index;
  final int selectedIndex;
  final Function(int) onTap;

  const _SidebarItem(
    this.icon,
    this.label,
    this.index,
    this.selectedIndex,
    this.onTap,
  );

  @override
  Widget build(BuildContext context) {
    final isSelected = index == selectedIndex;
    return InkWell(
      onTap: () => onTap(index),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF8B4F6B).withValues(alpha: 0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected ? const Color(0xFF8B4F6B) : Colors.grey,
              size: 22,
            ),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                color: isSelected
                    ? const Color(0xFF8B4F6B)
                    : Colors.grey.shade700,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
