import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:table_calendar/table_calendar.dart';

class HabitViewPage extends StatefulWidget {
  final String habitId;
  final String habitName;

  const HabitViewPage({
    super.key,
    required this.habitId,
    required this.habitName,
  });

  @override
  State<HabitViewPage> createState() => _HabitViewPageState();
}

class _HabitViewPageState extends State<HabitViewPage> {
  final DateTime _today = DateTime.now();
  late DateTime _focusedDay;
  late DateTime _selectedDay;

  Set<DateTime> _completedDays = {};
  bool _isTodayCompleted = false;

  final user = FirebaseAuth.instance.currentUser;

  @override
  void initState() {
    super.initState();
    _focusedDay = DateTime(_today.year, _today.month, _today.day);
    _selectedDay = _focusedDay;
    _loadCompletedDates();
  }

  Future<void> _loadCompletedDates() async {
    if (user == null) return;

    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user!.uid)
        .collection('habits')
        .doc(widget.habitId)
        .get();

    if (doc.exists) {
      final data = doc.data();
      final completions = data?['completions'] ?? {};
      final dates = completions.keys.map((dateStr) {
        return DateFormat('yyyy-MM-dd').parse(dateStr);
      }).toSet();

      setState(() {
        _completedDays = dates;
        _isTodayCompleted = _completedDays.contains(_focusedDay);
      });
    }
  }

  Future<void> _markTodayAsCompleted() async {
    if (user == null) return;

    final formattedDate = DateFormat('yyyy-MM-dd').format(_focusedDay);

    final docRef = FirebaseFirestore.instance
        .collection('users')
        .doc(user!.uid)
        .collection('habits')
        .doc(widget.habitId);

    try {
      await docRef.update({
        'completions.$formattedDate': true,
      });

      setState(() {
        _completedDays.add(_focusedDay);
        _isTodayCompleted = true;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Marked today as completed")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Error updating Firestore")),
      );
    }
  }

  bool _isSameDay(DateTime? a, DateTime b) {
    return a?.year == b.year && a?.month == b.month && a?.day == b.day;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.habitName)),
      body: Column(
        children: [
          TableCalendar(
            firstDay: DateTime.utc(2024, 1, 1),
            lastDay: DateTime.utc(2030, 12, 31),
            focusedDay: _focusedDay,
            selectedDayPredicate: (day) => _isSameDay(_selectedDay, day),
            calendarFormat: CalendarFormat.month,
            headerStyle: const HeaderStyle(formatButtonVisible: false),
            calendarStyle: CalendarStyle(
              todayDecoration: BoxDecoration(
                color: Colors.deepPurple.shade400,
                shape: BoxShape.circle,
              ),
              selectedDecoration: const BoxDecoration(
                color: Colors.green,
                shape: BoxShape.circle,
              ),
            ),
            eventLoader: (day) => _completedDays.contains(day) ? ['done'] : [],
            calendarBuilders: CalendarBuilders(
              markerBuilder: (context, date, events) {
                final isToday = _isSameDay(date, _focusedDay);
                if (events.isNotEmpty && !isToday) {
                  return const Positioned(
                    right: 4,
                    bottom: 4,
                    child: Icon(Icons.check_circle, color: Colors.green, size: 16),
                  );
                }
                return null;
              },
            ),
            enabledDayPredicate: (day) {
              return _isSameDay(day, _focusedDay) && !_isTodayCompleted;
            },
            onDaySelected: (selectedDay, focusedDay) {
              if (_isSameDay(selectedDay, _focusedDay) && !_isTodayCompleted) {
                setState(() {
                  _selectedDay = selectedDay;
                  _focusedDay = focusedDay;
                });
              }
            },
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            icon: const Icon(Icons.check),
            label: const Text("Mark Today as Completed"),
            onPressed: !_isTodayCompleted ? _markTodayAsCompleted : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: !_isTodayCompleted ? Colors.green : Colors.grey,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
