import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../services/auth_service.dart';

class AppointmentsScreen extends StatefulWidget {
  const AppointmentsScreen({super.key});

  @override
  State<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen> {
  List _appointments = [];
  List _services = [];
  List _staff = [];
  bool _isLoading = true;
  bool _isAdmin = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final auth = Provider.of<AuthService>(context, listen: false);
    _isAdmin = auth.isAdmin;
    final headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${auth.token}',
    };

    // Admin vidi sve termine, korisnik samo svoje
    final appointmentsUrl = _isAdmin
        ? 'https://localhost:7296/api/Appointments/GetAll'
        : 'https://localhost:7296/api/Appointments/GetMyAppointments';

    final results = await Future.wait([
      http.get(Uri.parse(appointmentsUrl), headers: headers),
      http.get(Uri.parse('https://localhost:7296/api/Services/GetAll')),
      http.get(Uri.parse('https://localhost:7296/api/Staff/GetAll')),
    ]);

    setState(() {
      if (results[0].statusCode == 200)
        _appointments = jsonDecode(results[0].body);
      if (results[1].statusCode == 200) _services = jsonDecode(results[1].body);
      if (results[2].statusCode == 200) _staff = jsonDecode(results[2].body);
      _isLoading = false;
    });
  }

  Future<void> _createAppointment() async {
    int? selectedServiceId;
    int? selectedStaffId;
    DateTime? selectedDate;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Row(
            children: [
              Icon(Icons.add_circle, color: Color(0xFF8B4F6B)),
              SizedBox(width: 8),
              Text('Novi termin'),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<int>(
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Usluga',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.cut, color: Color(0xFF8B4F6B)),
                  ),
                  items: _services
                      .map(
                        (s) => DropdownMenuItem(
                          value: s['id'] as int,
                          child: Text('${s['name']} - ${s['price']} KM'),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setS(() => selectedServiceId = v),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<int>(
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Radnik',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.person, color: Color(0xFF8B4F6B)),
                  ),
                  items: _staff
                      .map(
                        (s) => DropdownMenuItem(
                          value: s['id'] as int,
                          child: Text('${s['firstName']} ${s['lastName']}'),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setS(() => selectedStaffId = v),
                ),
                const SizedBox(height: 16),
                InkWell(
                  onTap: () async {
                    final date = await showDatePicker(
                      context: ctx,
                      initialDate: DateTime.now().add(const Duration(days: 1)),
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 30)),
                    );
                    if (date != null) {
                      final time = await showTimePicker(
                        context: ctx,
                        initialTime: const TimeOfDay(hour: 10, minute: 0),
                      );
                      if (time != null) {
                        setS(
                          () => selectedDate = DateTime(
                            date.year,
                            date.month,
                            date.day,
                            time.hour,
                            time.minute,
                          ),
                        );
                      }
                    }
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade400),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.calendar_today,
                          color: Color(0xFF8B4F6B),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            selectedDate == null
                                ? 'Odaberi datum i vrijeme'
                                : '${selectedDate!.day}.${selectedDate!.month}.${selectedDate!.year} u ${selectedDate!.hour.toString().padLeft(2, '0')}:${selectedDate!.minute.toString().padLeft(2, '0')}',
                            style: TextStyle(
                              color: selectedDate == null
                                  ? Colors.grey.shade600
                                  : Colors.black,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Otkazi', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF8B4F6B),
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                if (selectedServiceId == null ||
                    selectedStaffId == null ||
                    selectedDate == null) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    const SnackBar(content: Text('Popunite sva polja!')),
                  );
                  return;
                }
                final auth = Provider.of<AuthService>(context, listen: false);
                final response = await http.post(
                  Uri.parse(
                    'https://localhost:7296/api/Appointments/CreateAppointment',
                  ),
                  headers: {
                    'Content-Type': 'application/json',
                    'Authorization': 'Bearer ${auth.token}',
                  },
                  body: jsonEncode({
                    'serviceId': selectedServiceId,
                    'staffId': selectedStaffId,
                    'appointmentDate': selectedDate!.toIso8601String(),
                  }),
                );
                if (!ctx.mounted) return;
                Navigator.pop(ctx);
                if (response.statusCode == 200) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Termin uspjesno kreiran!'),
                      backgroundColor: Colors.green,
                    ),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Greska: ${response.body}'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
                _loadData();
              },
              child: const Text('Sacuvaj'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _cancelAppointment(int id) async {
    final auth = Provider.of<AuthService>(context, listen: false);
    await http.put(
      Uri.parse(
        'https://localhost:7296/api/Appointments/CancelAppointment/$id',
      ),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${auth.token}',
      },
    );
    _loadData();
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

  Color _statusColor(String status) {
    switch (status) {
      case 'Completed':
        return Colors.green;
      case 'Cancelled':
        return Colors.red;
      case 'Confirmed':
        return Colors.blue;
      default:
        return Colors.orange;
    }
  }

  String _statusText(String status) {
    switch (status) {
      case 'Completed':
        return 'Zavrseno';
      case 'Cancelled':
        return 'Otkazano';
      case 'Confirmed':
        return 'Potvrdjeno';
      default:
        return 'Na cekanju';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF5FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFF8B4F6B),
        foregroundColor: Colors.white,
        title: Text(_isAdmin ? 'Svi termini' : 'Moji termini'),
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF8B4F6B)),
            )
          : _appointments.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: const Color(0xFF8B4F6B).withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.calendar_today,
                      size: 64,
                      color: Color(0xFF8B4F6B),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _isAdmin ? 'Nema zakazanih termina' : 'Nemate termina',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (!_isAdmin) ...[
                    Text(
                      'Kliknite na dugme + da kreirate prvi termin',
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: _createAppointment,
                      icon: const Icon(Icons.add),
                      label: const Text('Naruci se'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF8B4F6B),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _appointments.length,
              itemBuilder: (context, index) {
                final a = _appointments[index];
                final status = a['status'] ?? 'Pending';
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF8B4F6B).withValues(alpha: 0.08),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: const Color(
                                  0xFF8B4F6B,
                                ).withValues(alpha: 0.1),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.content_cut,
                                color: Color(0xFF8B4F6B),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    a['service']?['name'] ?? 'Usluga',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  // Admin vidi ime korisnika
                                  if (_isAdmin && a['user'] != null)
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.account_circle,
                                          size: 14,
                                          color: Colors.grey.shade500,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          '${a['user']?['firstName'] ?? ''} ${a['user']?['lastName'] ?? ''}',
                                          style: TextStyle(
                                            color: Colors.grey.shade700,
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.person,
                                        size: 14,
                                        color: Colors.grey.shade500,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        '${a['staff']?['firstName'] ?? ''} ${a['staff']?['lastName'] ?? ''}',
                                        style: TextStyle(
                                          color: Colors.grey.shade600,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.calendar_today,
                                        size: 14,
                                        color: Colors.grey.shade500,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        a['appointmentDate']
                                            .toString()
                                            .substring(0, 16)
                                            .replaceAll('T', ' '),
                                        style: TextStyle(
                                          color: Colors.grey.shade600,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: _statusColor(status),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                _statusText(status),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            const Spacer(),
                            // Admin moze mijenjati status
                            if (_isAdmin)
                              PopupMenuButton<String>(
                                icon: const Icon(
                                  Icons.more_vert,
                                  color: Color(0xFF8B4F6B),
                                ),
                                onSelected: (s) => _updateStatus(a['id'], s),
                                itemBuilder: (_) => [
                                  const PopupMenuItem(
                                    value: 'Pending',
                                    child: Text('Na cekanju'),
                                  ),
                                  const PopupMenuItem(
                                    value: 'Confirmed',
                                    child: Text('Potvrdjeno'),
                                  ),
                                  const PopupMenuItem(
                                    value: 'Completed',
                                    child: Text('Zavrseno'),
                                  ),
                                  const PopupMenuItem(
                                    value: 'Cancelled',
                                    child: Text('Otkazano'),
                                  ),
                                ],
                              )
                            else if (status == 'Pending' ||
                                status == 'Confirmed')
                              TextButton(
                                onPressed: () => _cancelAppointment(a['id']),
                                child: const Text(
                                  'Otkazi',
                                  style: TextStyle(
                                    color: Colors.red,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: _isAdmin
          ? null
          : FloatingActionButton.extended(
              onPressed: _createAppointment,
              backgroundColor: const Color(0xFF8B4F6B),
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add),
              label: const Text('Naruci se'),
            ),
    );
  }
}
