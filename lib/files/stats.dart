import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  Future<Map<String, dynamic>> _getStats() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return {};

    final snapshot = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('habits')
        .get();

    final habits = snapshot.docs;
    final total = habits.length;

    int completed = 0;
    int pending = 0;
    int currentStreak = 0;
    int longestStreak = 0;

    final today = DateTime.now();
    final todayKey =
        "${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}";

    for (var doc in habits) {
      final data = doc.data();
      final completions = Map<String, dynamic>.from(data['completions'] ?? {});

      if (completions[todayKey] == true) {
        completed++;
      }

      // Calculate current streak
      int streak = 0;
      for (int i = 0; i < 365; i++) {
        final date = today.subtract(Duration(days: i));
        final key = "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
        if (completions[key] == true) {
          streak++;
        } else {
          break;
        }
      }
      currentStreak = streak > currentStreak ? streak : currentStreak;

      // Calculate longest streak
      int maxStreak = 0;
      int tempStreak = 0;
      for (int i = 0; i < 365; i++) {
        final date = today.subtract(Duration(days: i));
        final key = "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
        if (completions[key] == true) {
          tempStreak++;
          if (tempStreak > maxStreak) maxStreak = tempStreak;
        } else {
          tempStreak = 0;
        }
      }
      if (maxStreak > longestStreak) longestStreak = maxStreak;
    }

    pending = total - completed;
    final completionRate = total > 0 ? (completed / total * 100).toStringAsFixed(1) : '0';

    return {
      'total': total,
      'completed': completed,
      'pending': pending,
      'completionRate': completionRate,
      'currentStreak': currentStreak,
      'longestStreak': longestStreak,
    };
  }

  @override
  Widget build(BuildContext context) {
    final themeColor = Theme.of(context).scaffoldBackgroundColor;

    return Scaffold(
      appBar: AppBar(
        title: Text("Habit Stats", style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      backgroundColor: themeColor,
      body: FutureBuilder<Map<String, dynamic>>(
        future: _getStats(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final stats = snapshot.data ?? {};
          final total = stats['total'] ?? 0;
          final completed = stats['completed'] ?? 0;
          final pending = stats['pending'] ?? 0;
          final completionRate = stats['completionRate'] ?? '0';
          final currentStreak = stats['currentStreak'] ?? 0;
          final longestStreak = stats['longestStreak'] ?? 0;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Bar Chart Card
                Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 4,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Today's Habit Status",
                          style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 18),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          height: 200,
                          child: BarChart(
                            BarChartData(
                              alignment: BarChartAlignment.center,
                              borderData: FlBorderData(show: false),
                              groupsSpace: 40,
                              titlesData: FlTitlesData(
                                bottomTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    getTitlesWidget: (value, meta) {
                                      final style = GoogleFonts.poppins(fontSize: 12);
                                      switch (value.toInt()) {
                                        case 0:
                                          return Transform.rotate(
                                            angle: -0.5,
                                            child: Text('Completed', style: style),
                                          );
                                        case 1:
                                          return Transform.rotate(
                                            angle: -0.5,
                                            child: Text('Pending', style: style),
                                          );
                                        default:
                                          return const SizedBox.shrink();
                                      }
                                    },
                                  ),
                                ),
                                leftTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    reservedSize: 40,
                                    interval: 1,
                                    getTitlesWidget: (value, meta) {
                                      return Text(
                                        value.toInt().toString(),
                                        style: GoogleFonts.poppins(
                                          fontSize: 12,
                                          color: Colors.white,
                                        ),
                                        textAlign: TextAlign.right,
                                      );
                                    },
                                  ),
                                ),
                                topTitles: AxisTitles(
                                  sideTitles: SideTitles(showTitles: false),
                                ),
                                rightTitles: AxisTitles(
                                  sideTitles: SideTitles(showTitles: false),
                                ),
                              ),
                              barGroups: [
                                BarChartGroupData(
                                  x: 0,
                                  barRods: [
                                    BarChartRodData(
                                      toY: completed.toDouble(),
                                      color: Colors.green,
                                      width: 20,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ],
                                ),
                                BarChartGroupData(
                                  x: 1,
                                  barRods: [
                                    BarChartRodData(
                                      toY: pending.toDouble(),
                                      color: Colors.redAccent,
                                      width: 20,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Stats Card
                Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 4,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildStatRow("Total habits", "$total",context),
                        _buildStatRow("Completed Today", "$completed",context),
                        _buildStatRow("Pending Today", "$pending",context),
                        _buildStatRow("Completion Rate", "$completionRate%",context),
                        _buildStatRow("Current Streak", "$currentStreak days",context),
                        _buildStatRow("Longest Streak", "$longestStreak days",context),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatRow(String label, String value, BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = Theme.of(context).textTheme.bodyMedium?.color ?? (isDark ? Colors.white : Colors.black);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Text(label, style: GoogleFonts.poppins(fontSize: 15, color: textColor)),
          const Spacer(),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
  }
