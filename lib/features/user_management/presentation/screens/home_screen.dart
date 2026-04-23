import 'package:flutter/material.dart';
import 'package:zenverse/util/appstyles.dart';
import 'package:zenverse/util/size_config.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:zenverse/features/user_management/data/event_repository.dart';
import 'package:zenverse/features/user_management/presentation/screens/event_details_screen.dart';

enum DateFilter { thisWeek, thisMonth, thisYear }

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  final Set<String> _selectedCities = <String>{};
  DateFilter? _dateFilter;

  Stream<QuerySnapshot> _eventsStream() => EventRepository().getEvents();

  final List<String> _cityOptions = const <String>[
    'Chennai',
    'Salem',
    'Namakkal',
    'Coimbatore',
    'Trichy',
    'Vellore',
    'Bengaluru',
    'Mysuru',
    'Manipal',
    'Hyderabad',
    'Vijayawada',
    'Guntur',
    'Tirupati',
    'Trivandrum',
    'Kochi',
    'Calicut',
    'Others',
  ];

  Set<String> get _predefinedCitiesLower => _cityOptions
      .where((c) => c != 'Others')
      .map((c) => c.toLowerCase())
      .toSet();

  void _openLocationFilter() {
    final Set<String> tempSelection = Set<String>.from(_selectedCities);
    showModalBottomSheet(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Filter by Location', style: Appstyles.titleTextStyle.copyWith(color: Appstyles.mainBlue)),
                  const SizedBox(height: 12),
                  Flexible(
                    child: SingleChildScrollView(
                      child: Column(
                        children: _cityOptions.map((city) {
                          final bool checked = tempSelection.contains(city);
                          return CheckboxListTile(
                            value: checked,
                            onChanged: (val) {
                              setModalState(() {
                                if (val == true) {
                                  tempSelection.add(city);
                                } else {
                                  tempSelection.remove(city);
                                }
                              });
                            },
                            title: Text(city, style: Appstyles.normalTextStyle),
                            controlAffinity: ListTileControlAffinity.leading,
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      TextButton(
                        onPressed: () {
                          setState(() {
                            _selectedCities.clear();
                          });
                          Navigator.pop(context);
                        },
                        child: Text('Clear', style: Appstyles.normalTextStyle.copyWith(color: Colors.red)),
                      ),
                      const Spacer(),
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _selectedCities
                              ..clear()
                              ..addAll(tempSelection);
                          });
                          Navigator.pop(context);
                        },
                        child: const Text('Apply'),
                      ),
                    ],
                  )
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _openDateFilter() {
    DateFilter? temp = _dateFilter;
    showModalBottomSheet(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Filter by Date', style: Appstyles.titleTextStyle.copyWith(color: Appstyles.mainBlue)),
                  const SizedBox(height: 8),
                  RadioListTile<DateFilter>(
                    value: DateFilter.thisWeek,
                    groupValue: temp,
                    onChanged: (v) => setModalState(() => temp = v),
                    title: Text('This week', style: Appstyles.normalTextStyle),
                  ),
                  RadioListTile<DateFilter>(
                    value: DateFilter.thisMonth,
                    groupValue: temp,
                    onChanged: (v) => setModalState(() => temp = v),
                    title: Text('This month', style: Appstyles.normalTextStyle),
                  ),
                  RadioListTile<DateFilter>(
                    value: DateFilter.thisYear,
                    groupValue: temp,
                    onChanged: (v) => setModalState(() => temp = v),
                    title: Text('This year', style: Appstyles.normalTextStyle),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      TextButton(
                        onPressed: () {
                          setState(() => _dateFilter = null);
                          Navigator.pop(context);
                        },
                        child: Text('Clear', style: Appstyles.normalTextStyle.copyWith(color: Colors.red)),
                      ),
                      const Spacer(),
                      ElevatedButton(
                        onPressed: () {
                          setState(() => _dateFilter = temp);
                          Navigator.pop(context);
                        },
                        child: const Text('Apply'),
                      ),
                    ],
                  )
                ],
              ),
            );
          },
        );
      },
    );
  }

  bool _matchesSearch(Map<String, dynamic> data) {
    if (_searchQuery.isEmpty) return true;
    final String q = _searchQuery.toLowerCase();
    final String fest = (data['festName'] ?? '').toString().toLowerCase();
    final String venue = (data['venue'] ?? '').toString().toLowerCase();
    final String city = (data['city'] ?? '').toString().toLowerCase();
    final String caption = (data['caption'] ?? '').toString().toLowerCase();
    return fest.contains(q) || venue.contains(q) || city.contains(q) || caption.contains(q);
  }

  bool _matchesCity(Map<String, dynamic> data) {
    if (_selectedCities.isEmpty) return true;
    final String city = (data['city'] ?? '').toString();
    if (city.isEmpty) return _selectedCities.contains('Others');
    final String cityLower = city.toLowerCase();
    if (_selectedCities.contains('Others') && !_predefinedCitiesLower.contains(cityLower)) {
      return true;
    }
    return _selectedCities.any((c) => c.toLowerCase() == cityLower);
  }

  DateTime? _parseStartDate(Map<String, dynamic> data) {
    final String? raw = data['startDate'] as String?;
    if (raw == null || raw.isEmpty) return null;
    final String iso = raw.contains('T') ? raw.split('T').first : raw;
    try {
      return DateTime.parse(iso);
    } catch (_) {
      return null;
    }
  }

  DateTime? _parseEndDate(Map<String, dynamic> data) {
    final String? raw = data['endDate'] as String?;
    if (raw == null || raw.isEmpty) return null;
    final String iso = raw.contains('T') ? raw.split('T').first : raw;
    try {
      return DateTime.parse(iso);
    } catch (_) {
      return null;
    }
  }

  bool _isExpired(Map<String, dynamic> data) {
    final DateTime now = DateTime.now();
    final DateTime? end = _parseEndDate(data);
    if (end != null) {
      // Consider expired if end date is before today
      final DateTime endOfEndDay = DateTime(end.year, end.month, end.day, 23, 59, 59);
      return endOfEndDay.isBefore(now);
    }
    final DateTime? start = _parseStartDate(data);
    if (start != null) {
      return start.isBefore(now);
    }
    return false;
  }

  bool _matchesDate(Map<String, dynamic> data) {
    if (_dateFilter == null) return true;
    final DateTime? start = _parseStartDate(data);
    if (start == null) return false;
    final DateTime now = DateTime.now();
    switch (_dateFilter!) {
      case DateFilter.thisWeek:
        final DateTime weekStart = DateTime(now.year, now.month, now.day).subtract(Duration(days: now.weekday - 1));
        final DateTime weekEnd = weekStart.add(const Duration(days: 7)).subtract(const Duration(seconds: 1));
        return !start.isBefore(weekStart) && !start.isAfter(weekEnd);
      case DateFilter.thisMonth:
        final DateTime monthStart = DateTime(now.year, now.month, 1);
        final DateTime monthEnd = DateTime(now.year, now.month + 1, 1).subtract(const Duration(seconds: 1));
        return !start.isBefore(monthStart) && !start.isAfter(monthEnd);
      case DateFilter.thisYear:
        final DateTime yearStart = DateTime(now.year, 1, 1);
        final DateTime yearEnd = DateTime(now.year + 1, 1, 1).subtract(const Duration(seconds: 1));
        return !start.isBefore(yearStart) && !start.isAfter(yearEnd);
    }
  }

  @override
  Widget build(BuildContext context) {
  // Ensure SizeConfig is initialized before any proportional size lookups
  SizeConfig.init(context);
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 40),
            
            // Welcome Section
            Text(
              'Welcome to ZenVerse',
              style: Appstyles.headingTextStyle.copyWith(
                color: Appstyles.mainBlue,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Discover amazing events around you',
              style: Appstyles.normalTextStyle.copyWith(
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 32),
            
            // Search Bar
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.2),
                    spreadRadius: 1,
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (v) => setState(() => _searchQuery = v.trim()),
                decoration: InputDecoration(
                  hintText: 'Search events...',
                  hintStyle: Appstyles.normalTextStyle.copyWith(
                    color: Colors.grey[400],
                    fontSize: SizeConfig.getProportionateScreenHeight(16),
                  ),
                  prefixIcon: Icon(
                    Icons.search,
                    color: Appstyles.mainBlue,
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 15,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            
            // Filter Chips
            Row(
              children: [
                GestureDetector(
                  onTap: _openLocationFilter,
                  child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Appstyles.mainBlue, Appstyles.mainBlue.withOpacity(0.8)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: [
                      BoxShadow(
                        color: Appstyles.mainBlue.withOpacity(0.3),
                        spreadRadius: 1,
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.location_on,
                          color: Colors.white,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Location',
                          style: Appstyles.normalTextStyle.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: SizeConfig.getProportionateScreenHeight(14),
                          ),
                        ),
                      ],
                    ),
                  ),
                )),
                const SizedBox(width: 12),
                GestureDetector(
                  onTap: _openDateFilter,
                  child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Appstyles.mainGreen, Appstyles.mainGreen.withOpacity(0.8)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: [
                      BoxShadow(
                        color: Appstyles.mainGreen.withOpacity(0.3),
                        spreadRadius: 1,
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.calendar_today,
                          color: Colors.white,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Date',
                          style: Appstyles.normalTextStyle.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: SizeConfig.getProportionateScreenHeight(14),
                          ),
                        ),
                      ],
                    ),
                  ),
                )),
              ],
            ),
            const SizedBox(height: 32),
            
            // Content Area - Events list
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _eventsStream(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.event_note,
                            size: 80,
                            color: Colors.grey[300],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No events found',
                            style: Appstyles.titleTextStyle.copyWith(
                              color: Colors.grey[600],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Try adjusting your search or filters',
                            style: Appstyles.normalTextStyle.copyWith(
                              color: Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  final docs = snapshot.data!.docs;

                  final filteredDocs = docs.where((d) {
                    final data = d.data() as Map<String, dynamic>;
                    return _matchesSearch(data) && _matchesCity(data) && _matchesDate(data);
                  }).toList();

                  return ListView.separated(
                    itemCount: filteredDocs.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 16),
                    itemBuilder: (context, index) {
                      final doc = filteredDocs[index];
                      final data = doc.data() as Map<String, dynamic>;
                      final posterUrl = data['posterUrl'] as String?;
                      final festName = (data['festName'] ?? '') as String;
                      final venue = (data['venue'] ?? '') as String;
                      final city = (data['city'] ?? '') as String;
                      final startDate = (data['startDate'] ?? '') as String;
                      final String startDateText = () {
                        if (startDate.isEmpty) return '-';
                        final String iso = startDate.contains('T')
                            ? startDate.split('T').first
                            : startDate;
                        final List<String> parts = iso.split('-');
                        if (parts.length == 3 && parts[0].length >= 2) {
                          final String y = parts[0];
                          final String m = parts[1];
                          final String d = parts[2];
                          return '${d}/${m}/${y.substring(y.length - 2)}';
                        }
                        return iso;
                      }();
                      // likes removed with like feature

                      final bool isExpired = _isExpired(data);
                      return InkWell(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => EventDetailsScreen(eventId: doc.id),
                            ),
                          );
                        },
                        child: Stack(
                          children: [
                            isExpired
                                ? ColorFiltered(
                                    colorFilter: const ColorFilter.matrix(<double>[
                                      0.2126, 0.7152, 0.0722, 0, 0,
                                      0.2126, 0.7152, 0.0722, 0, 0,
                                      0.2126, 0.7152, 0.0722, 0, 0,
                                      0, 0, 0, 1, 0,
                                    ]),
                                    child: _EventCard(
                                      posterUrl: posterUrl,
                                      festName: festName,
                                      city: city,
                                      venue: venue,
                                      startDateText: startDateText,
                                      eventId: doc.id,
                                    ),
                                  )
                                : _EventCard(
                                    posterUrl: posterUrl,
                                    festName: festName,
                                    city: city,
                                    venue: venue,
                                    startDateText: startDateText,
                                    eventId: doc.id,
                                  ),
                            if (isExpired)
                              Positioned(
                                top: 8,
                                left: 8,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.redAccent,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    'Expired',
                                    style: Appstyles.normalTextStyle.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EventCard extends StatelessWidget {
  final String? posterUrl;
  final String festName;
  final String city;
  final String venue;
  final String startDateText;
  final String eventId;

  const _EventCard({
    required this.posterUrl,
    required this.festName,
    required this.city,
    required this.venue,
    required this.startDateText,
    required this.eventId,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Text(
                        festName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Appstyles.titleTextStyle.copyWith(
                          color: Appstyles.mainBlue,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      startDateText,
                      style: Appstyles.titleTextStyle.copyWith(
                        color: Appstyles.mainGreen,
                        fontSize: SizeConfig.getProportionateScreenHeight(18),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  venue.isNotEmpty ? venue + ', ' + city : '-',
                  style: Appstyles.normalTextStyle.copyWith(
                    color: Colors.grey[700],
                    fontSize: SizeConfig.getProportionateScreenHeight(13),
                  ),
                ),
              ],
            ),
          ),
          if (posterUrl != null && posterUrl!.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.zero,
              child: Image.network(
                posterUrl!,
                height: 180,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: _SaveRow(eventId: eventId),
          ),
        ],
      ),
    );
  }
}

class _SaveRow extends StatefulWidget {
  final String eventId;
  const _SaveRow({required this.eventId});

  @override
  State<_SaveRow> createState() => _SaveRowState();
}

class _SaveRowState extends State<_SaveRow> {
  bool _isSaving = false;
  bool? _overrideSaved; // null -> follow stream; otherwise use this value optimistically

  @override
  Widget build(BuildContext context) {
    final String? uid = FirebaseAuth.instance.currentUser?.uid;
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: uid == null
          ? const Stream.empty()
          : FirebaseFirestore.instance.collection('users').doc(uid).snapshots(),
      builder: (context, snap) {
        final Map<String, dynamic> userData = snap.data?.data() ?? <String, dynamic>{};
        final Set<String> saved =
            ((userData['savedEvents'] as List<dynamic>? ?? <dynamic>[])
                    .map((e) => e.toString())
                    .toSet());

        final bool isSavedFromStream = saved.contains(widget.eventId);
        final bool isSaved = _overrideSaved ?? isSavedFromStream;

        return Row(
          children: [
            const Spacer(),
            _isSaving
                ? SizedBox(
                    height: 24,
                    width: 24,
                    child: const CircularProgressIndicator(strokeWidth: 2),
                  )
                : IconButton(
                    icon: Icon(
                      isSaved ? Icons.bookmark : Icons.bookmark_border,
                      color: isSaved ? Appstyles.mainBlue : Colors.grey[600],
                    ),
                    onPressed: uid == null
                        ? null
                        : () async {
                            if (_isSaving) return;
                            // If already saved, confirm before removing
                            if (isSaved) {
                              final bool? confirm = await showDialog<bool>(
                                context: context,
                                builder: (ctx) {
                                  return AlertDialog(
                                    title: const Text('Remove from saved?'),
                                    content: const Text('Are you sure you want to remove this event from your saved list?'),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.of(ctx).pop(false),
                                        child: const Text('Cancel'),
                                      ),
                                      TextButton(
                                        onPressed: () => Navigator.of(ctx).pop(true),
                                        child: const Text('Remove'),
                                      ),
                                    ],
                                  );
                                },
                              );
                              if (confirm != true) return;
                              setState(() {
                                _isSaving = true;
                                _overrideSaved = false; // optimistic unsave
                              });
                              try {
                                await EventRepository().toggleSave(widget.eventId);
                              } finally {
                                if (mounted) setState(() {
                                  _isSaving = false;
                                  _overrideSaved = null; // return to stream truth
                                });
                              }
                            } else {
                              setState(() {
                                _isSaving = true;
                                _overrideSaved = true; // optimistic save
                              });
                              try {
                                await EventRepository().toggleSave(widget.eventId);
                              } finally {
                                if (mounted) setState(() {
                                  _isSaving = false;
                                  _overrideSaved = null; // return to stream truth
                                });
                              }
                            }
                          },
                  ),
          ],
        );
      },
    );
  }
}
