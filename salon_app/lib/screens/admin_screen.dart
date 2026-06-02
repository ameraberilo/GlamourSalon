import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../services/auth_service.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List _appointments = [];
  List _staff = [];
  String _busiestHours = '';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadData();
  }

  Future<void> _loadData() async {
    final auth = Provider.of<AuthService>(context, listen: false);
    final headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${auth.token}',
    };

    final results = await Future.wait([
      http.get(Uri.parse('https://localhost:7296/api/Appointments/GetAll'), headers: headers),
      http.get(Uri.parse('https://localhost:7296/api/Staff/GetAll')),
      http.get(Uri.parse('https://localhost:7296/api/Appointments/GetBusiestHours'), headers: headers),
    ]);

    setState(() {
      if (results[0].statusCode == 200) _appointments = jsonDecode(results[0].body);
      if (results[1].statusCode == 200) _staff = jsonDecode(results[1].body);
      if (results[2].statusCode == 200) _busiestHours = jsonDecode(results[2].body);
      _isLoading = false;
    });
  }

  Future<void> _updateStatus(int id, String status) async {
    final auth = Provider.of<AuthService>(context, listen: false);
    await http.put(
      Uri.parse('https://localhost:7296/api/Appointments/UpdateStatus/$id'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${auth.token}',
      },
      body: jsonEncode(status),
    );
    _loadData();
  }

  Future<void> _addStaff() async {
    final firstNameCtrl = TextEditingController();
    final lastNameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Dodaj radnika'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: firstNameCtrl, decoration: const InputDecoration(labelText: 'Ime', border: OutlineInputBorder())),
            const SizedBox(height: 12),
            TextField(controller: lastNameCtrl, decoration: const InputDecoration(labelText: 'Prezime', border: OutlineInputBorder())),
            const SizedBox(height: 12),
            TextField(controller: emailCtrl, decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder())),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Otkazi')),
          ElevatedButton(
            onPressed: () async {
              final auth = Provider.of<AuthService>(context, listen: false);
              await http.post(
                Uri.parse('https://localhost:7296/api/Staff/Create'),
                headers: {
                  'Content-Type': 'application/json',
                  'Authorization': 'Bearer ${auth.token}',
                },
                body: jsonEncode({
                  'firstName': firstNameCtrl.text,
                  'lastName': lastNameCtrl.text,
                  'email': emailCtrl.text,
                }),
              );
              Navigator.pop(ctx);
              _loadData();
            },
            child: const Text('Dodaj'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Center(child: CircularProgressIndicator());

    return Column(
      children: [
        TabBar(
          controller: _tabController,
          labelColor: const Color(0xFF6C3483),
          tabs: const [
            Tab(text: 'Termini'),
            Tab(text: 'Radnici'),
            Tab(text: 'AI Analiza'),
          ],
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              // Termini
              ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _appointments.length,
                itemBuilder: (context, index) {
                  final a = _appointments[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      title: Text('${a['user']?['firstName']} ${a['user']?['lastName']}'),
                      subtitle: Text('${a['service']?['name']} - ${a['appointmentDate'].toString().substring(0, 16)}'),
                      trailing: DropdownButton<String>(
                        value: a['status'],
                        items: ['Pending', 'Confirmed', 'Completed', 'Cancelled']
                            .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                            .toList(),
                        onChanged: (v) => _updateStatus(a['id'], v!),
                      ),
                    ),
                  );
                },
              ),
              // Radnici
              Scaffold(
                body: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _staff.length,
                  itemBuilder: (context, index) {
                    final s = _staff[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: Color(0xFF6C3483),
                          child: Icon(Icons.person, color: Colors.white),
                        ),
                        title: Text('${s['firstName']} ${s['lastName']}'),
                        subtitle: Text(s['email'] ?? ''),
                      ),
                    );
                  },
                ),
                floatingActionButton: FloatingActionButton(
                  onPressed: _addStaff,
                  backgroundColor: const Color(0xFF6C3483),
                  child: const Icon(Icons.add, color: Colors.white),
                ),
              ),
              // AI Analiza
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('AI Analiza', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.access_time, color: Color(0xFF6C3483)),
                                SizedBox(width: 8),
                                Text('Najprometniji sati', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(_busiestHours),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}