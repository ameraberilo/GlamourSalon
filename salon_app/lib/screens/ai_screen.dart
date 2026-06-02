import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../services/auth_service.dart';

class AiScreen extends StatefulWidget {
  const AiScreen({super.key});

  @override
  State<AiScreen> createState() => _AiScreenState();
}

class _AiScreenState extends State<AiScreen> {
  List _allServices = [];
  List _recommended = [];
  bool _isLoading = true;
  bool _showResults = false;

  // Korisnicki izbori
  String? _selectedCategory;
  String? _selectedBudget;
  String? _selectedDuration;

  final _categories = [
    'Frizura',
    'Bojanje',
    'Manikura',
    'Pedikura',
    'Tretmani lica',
    'Masaza',
  ];
  final _budgets = ['Do 20 KM', '20-50 KM', 'Preko 50 KM'];
  final _durations = [
    'Brzo (do 30 min)',
    'Srednje (30-60 min)',
    'Opusteno (60+ min)',
  ];

  @override
  void initState() {
    super.initState();
    _loadServices();
  }

  Future<void> _loadServices() async {
    final response = await http.get(
      Uri.parse('https://localhost:7296/api/Services/GetAll'),
    );
    if (response.statusCode == 200) {
      setState(() {
        _allServices = jsonDecode(response.body);
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  void _generateRecommendation() {
    var results = List.from(_allServices);

    // Filter po kategoriji
    if (_selectedCategory != null) {
      results = results
          .where(
            (s) =>
                s['category'] != null &&
                s['category'].toString().toLowerCase() ==
                    _selectedCategory!.toLowerCase(),
          )
          .toList();
    }

    // Filter po budzetu
    if (_selectedBudget != null) {
      results = results.where((s) {
        final price = (s['price'] as num).toDouble();
        if (_selectedBudget == 'Do 20 KM') return price <= 20;
        if (_selectedBudget == '20-50 KM') return price > 20 && price <= 50;
        return price > 50;
      }).toList();
    }

    // Filter po trajanju
    if (_selectedDuration != null) {
      results = results.where((s) {
        final dur = s['durationMinutes'] as int;
        if (_selectedDuration!.startsWith('Brzo')) return dur <= 30;
        if (_selectedDuration!.startsWith('Srednje'))
          return dur > 30 && dur <= 60;
        return dur > 60;
      }).toList();
    }

    // Ako nema rezultata, fallback na sve iz kategorije ili sve
    if (results.isEmpty) {
      results = List.from(_allServices);
      results.shuffle();
      results = results.take(3).toList();
    } else {
      results.shuffle();
    }

    setState(() {
      _recommended = results;
      _showResults = true;
    });
  }

  void _reset() {
    setState(() {
      _selectedCategory = null;
      _selectedBudget = null;
      _selectedDuration = null;
      _showResults = false;
      _recommended = [];
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF8B4F6B)),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF8B4F6B), Color(0xFFAB47BC)],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Row(
              children: [
                Icon(Icons.auto_awesome, color: Colors.white, size: 36),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'AI Stilista',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Reci nam sta zelis, mi cemo predloziti najbolje za tebe',
                        style: TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          if (!_showResults) ...[
            // Pitanje 1 - kategorija
            _QuestionTitle('1. Sta te zanima?', Icons.category),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _categories
                  .map(
                    (c) => _ChoiceChip(
                      label: c,
                      selected: _selectedCategory == c,
                      onTap: () => setState(
                        () => _selectedCategory = _selectedCategory == c
                            ? null
                            : c,
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 24),

            // Pitanje 2 - budzet
            _QuestionTitle('2. Koji ti je budzet?', Icons.attach_money),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _budgets
                  .map(
                    (b) => _ChoiceChip(
                      label: b,
                      selected: _selectedBudget == b,
                      onTap: () => setState(
                        () => _selectedBudget = _selectedBudget == b ? null : b,
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 24),

            // Pitanje 3 - trajanje
            _QuestionTitle('3. Koliko vremena imas?', Icons.access_time),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _durations
                  .map(
                    (d) => _ChoiceChip(
                      label: d,
                      selected: _selectedDuration == d,
                      onTap: () => setState(
                        () => _selectedDuration = _selectedDuration == d
                            ? null
                            : d,
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 32),

            // Dugme
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _generateRecommendation,
                icon: const Icon(Icons.auto_awesome),
                label: const Text(
                  'Generisi preporuku',
                  style: TextStyle(fontSize: 16),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF8B4F6B),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],

          if (_showResults) ...[
            Row(
              children: [
                const Icon(Icons.auto_awesome, color: Color(0xFF8B4F6B)),
                const SizedBox(width: 8),
                const Text(
                  'Tvoje preporuke',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: _reset,
                  icon: const Icon(Icons.refresh, size: 18),
                  label: const Text('Ponovo'),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF8B4F6B),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF8B4F6B).withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.lightbulb,
                    color: Color(0xFF8B4F6B),
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'AI je pronasao ${_recommended.length} usluga na osnovu tvojih izbora!',
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF8B4F6B),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            ..._recommended.map(
              (s) => Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: const Color(0xFF8B4F6B).withValues(alpha: 0.2),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF8B4F6B).withValues(alpha: 0.08),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF8B4F6B), Color(0xFFAB47BC)],
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.auto_awesome,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s['name'],
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            s['description'] ?? '',
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(
                                    0xFF8B4F6B,
                                  ).withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  '${s['price']} KM',
                                  style: const TextStyle(
                                    color: Color(0xFF8B4F6B),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade100,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  '${s['durationMinutes']} min',
                                  style: TextStyle(
                                    color: Colors.grey.shade600,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _QuestionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF8B4F6B), size: 22),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}

class _ChoiceChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ChoiceChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF8B4F6B) : Colors.white,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: selected ? const Color(0xFF8B4F6B) : Colors.grey.shade300,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: const Color(0xFF8B4F6B).withValues(alpha: 0.3),
                    blurRadius: 8,
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (selected) ...[
              const Icon(Icons.check, color: Colors.white, size: 16),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: TextStyle(
                color: selected ? Colors.white : Colors.black87,
                fontWeight: selected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
