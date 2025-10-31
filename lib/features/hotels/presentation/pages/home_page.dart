import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../injection_container.dart' as di;
import '../../domain/repositories/hotel_repository.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController destinationController = TextEditingController();
  final DateFormat _df = DateFormat('EEE, d MMM');

  DateTime _checkIn = DateTime.now();
  DateTime _checkOut = DateTime.now().add(const Duration(days: 1));
  int _adults = 2;
  int _rooms = 1;

  AutocompleteResult? _selectedSuggestion;
  bool _suppressListener = false;
  Timer? _debounce;
  String _lastFetchedQuery = '';

  final List<Map<String, dynamic>> sampleHotels = const [
    { 'name': 'Seaside Resort', 'city': 'Goa', 'country': 'India' },
    { 'name': 'Mountain View Inn', 'city': 'Manali', 'country': 'India' },
    { 'name': 'Urban Stay', 'city': 'Bengaluru', 'country': 'India' },
  ];

  final List<AutocompleteResult> _suggestions = [];
  bool _loadingSuggestions = false;

  final List<String> _popularCities = const ['Mumbai', 'New Delhi', 'Bengaluru', 'Goa', 'Jaipur'];

  @override
  void initState() {
    super.initState();
    destinationController.addListener(_onChanged);
  }

  @override
  void dispose() {
    destinationController.removeListener(_onChanged);
    destinationController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onChanged() {
    if (_suppressListener) {
      _suppressListener = false;
      return;
    }
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      final q = destinationController.text.trim();
      if (q.isEmpty) {
        setState(() { _suggestions.clear(); });
        return;
      }
      if (_selectedSuggestion != null && q == _selectedSuggestion!.title) {
        return;
      }
      if (q == _lastFetchedQuery) {
        return;
      }
      _fetchSuggestions(q);
    });
  }

  Future<void> _fetchSuggestions(String q) async {
    _lastFetchedQuery = q;
    setState(() { _loadingSuggestions = true; });
    try {
      final repo = di.sl<HotelRepository>();
      final res = await repo.autocomplete(q);
      setState(() {
        _suggestions
          ..clear()
          ..addAll(res);
      });
    } catch (_) {
      setState(() { _suggestions.clear(); });
    } finally {
      setState(() { _loadingSuggestions = false; });
    }
  }

  void _onSelectSuggestion(AutocompleteResult s) {
    _debounce?.cancel();
    setState(() {
      _selectedSuggestion = s;
      _suppressListener = true;
      destinationController.text = s.title;
      _lastFetchedQuery = s.title; // mark as fetched to avoid immediate refetch
      _suggestions.clear();
    });
    FocusScope.of(context).unfocus();
  }

  void _onSearchHotels() {
    final s = _selectedSuggestion;
    if (s == null) return;
    final type = Uri.encodeComponent(s.searchType);
    final joined = s.searchQuery.map(Uri.encodeComponent).join(',');
    final ci = DateFormat('yyyy-MM-dd').format(_checkIn);
    final co = DateFormat('yyyy-MM-dd').format(_checkOut);
    context.go('/search?q=$joined&type=$type&ci=$ci&co=$co&rooms=$_rooms&adults=$_adults');
  }

  Widget _locationRow({required String city, required String country, String state = ''}) {
    final parts = [city, state, country].where((e) => e.isNotEmpty).toList();
    if (parts.isEmpty) return const SizedBox.shrink();
    return Row(
      children: [
        const Icon(Icons.location_on_outlined, size: 16, color: Colors.black45),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            parts.join(', '),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12, color: Colors.black54),
          ),
        ),
      ],
    );
  }

  Future<void> _prepareForPicker() async {
    _debounce?.cancel();
    setState(() {
      _suggestions.clear();
    });
    FocusScope.of(context).unfocus();
    await Future<void>.delayed(const Duration(milliseconds: 50));
  }

  Future<void> _pickCheckIn() async {
    await _prepareForPicker();
    final date = await showDatePicker(
      context: context,
      initialDate: _checkIn.isBefore(DateTime.now()) ? DateTime.now() : _checkIn,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date != null) {
      setState(() {
        _checkIn = date;
        if (!_checkOut.isAfter(_checkIn)) {
          _checkOut = _checkIn.add(const Duration(days: 1));
        }
      });
    }
  }

  Future<void> _pickCheckOut() async {
    await _prepareForPicker();
    final date = await showDatePicker(
      context: context,
      initialDate: _checkOut.isAfter(_checkIn) ? _checkOut : _checkIn.add(const Duration(days: 1)),
      firstDate: _checkIn.add(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 366)),
    );
    if (date != null) {
      setState(() {
        _checkOut = date;
      });
    }
  }

  void _adjustGuests(int delta) {
    setState(() {
      _adults = (_adults + delta).clamp(1, 6);
    });
  }

  void _adjustRooms(int delta) {
    setState(() {
      _rooms = (_rooms + delta).clamp(1, 4);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Discover Hotels'),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(14.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Where to?', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    TextField(
                      controller: destinationController,
                      textInputAction: TextInputAction.search,
                      onSubmitted: (_) {},
                      decoration: InputDecoration(
                        hintText: 'Enter destination (city, hotel, landmark)',
                        prefixIcon: const Icon(Icons.search),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                    if (_loadingSuggestions)
                      const Padding(
                        padding: EdgeInsets.only(top: 8),
                        child: LinearProgressIndicator(minHeight: 2),
                      ),
                    if (_suggestions.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 320),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 4))],
                            border: Border.all(color: Colors.grey, width: 0.1),
                          ),
                          child: ListView.separated(
                            shrinkWrap: true,
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            itemCount: _suggestions.length,
                            separatorBuilder: (_, __) => const Divider(height: 1),
                            itemBuilder: (context, index) {
                              final s = _suggestions[index];
                              return InkWell(
                                onTap: () => _onSelectSuggestion(s),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          const Icon(Icons.place_outlined, color: Colors.black54),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Text(
                                              s.title,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(fontWeight: FontWeight.w600),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 2),
                                      _locationRow(city: s.city, state: s.state, country: s.country),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _pickCheckIn,
                            icon: const Icon(Icons.calendar_today_outlined),
                            label: Text(_df.format(_checkIn)),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _pickCheckOut,
                            icon: const Icon(Icons.calendar_month_outlined),
                            label: Text(_df.format(_checkOut)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              const Text('Adults', style: TextStyle(fontWeight: FontWeight.w600)),
                              const Spacer(),
                              IconButton(onPressed: () => _adjustGuests(-1), icon: const Icon(Icons.remove_circle_outline)),
                              Text('$_adults'),
                              IconButton(onPressed: () => _adjustGuests(1), icon: const Icon(Icons.add_circle_outline)),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Row(
                            children: [
                              const Text('Rooms', style: TextStyle(fontWeight: FontWeight.w600)),
                              const Spacer(),
                              IconButton(onPressed: () => _adjustRooms(-1), icon: const Icon(Icons.remove_circle_outline)),
                              Text('$_rooms'),
                              IconButton(onPressed: () => _adjustRooms(1), icon: const Icon(Icons.add_circle_outline)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _onSearchHotels,
                        style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
                        child: const Text('Search Hotels'),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 18),
            const Text('Popular Cities', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _popularCities.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final city = _popularCities[index];
                  return ActionChip(
                    label: Text(city),
                    onPressed: () {
                      _selectedSuggestion = null;
                      _suppressListener = true;
                      destinationController.text = city;
                      _lastFetchedQuery = city;
                      _fetchSuggestions(city);
                    },
                  );
                },
              ),
            ),

            const SizedBox(height: 18),
            const Text('Trending Stays', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            ListView.separated(
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              itemCount: sampleHotels.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final h = sampleHotels[index];
                final name = h['name'] as String;
                final city = (h['city'] as String?) ?? '';
                final country = (h['country'] as String?) ?? '';
                return Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
                    child: Row(
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          alignment: Alignment.center,
                          child: const Icon(Icons.hotel, color: Colors.blue, size: 26),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name,
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 6),
                              _locationRow(city: city, country: country),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
