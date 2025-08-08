import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:trackmyhabit2/utils/habit_encryptor.dart';
import 'package:encrypt/encrypt.dart'; // For IV

import 'habit_view.dart';
import '../main.dart'; // So you can access `scheduleDailyNotificationAt1_30PM`

class TodayPage extends StatefulWidget {
  const TodayPage({super.key});

  @override
  State<TodayPage> createState() => _TodayPageState();
}

class _TodayPageState extends State<TodayPage> {
  final _auth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;

  String get todayDateFormatted =>
      DateFormat('yyyy-MM-dd').format(DateTime.now());

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // scheduleDailyNotificationAt1_30PM();
    });
  }

  /// Decrypt habit name safely
  Future<String> safelyDecrypt(dynamic encryptedData) async {
    try {
      if (encryptedData is Map<String, dynamic> &&
          encryptedData.containsKey('text') &&
          encryptedData.containsKey('iv')) {
        return await HabitEncryptor.decryptText(encryptedData);
      } else if (encryptedData is String) {
        return encryptedData;
      } else {
        return 'Unnamed';
      }
    } catch (e) {
      return 'Decryption Error';
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text("User not logged in")),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Today\'s Pending Habits',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Today, ${DateFormat('dd/MM/yyyy').format(DateTime.now())}',
              style: GoogleFonts.poppins(
                fontSize: 24,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).textTheme.bodyLarge?.color,
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _firestore
                    .collection('users')
                    .doc(user.uid)
                    .collection('habits')
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return Center(
                      child: Text(
                        'No habits found.',
                        style: GoogleFonts.poppins(
                          color: Theme.of(context).textTheme.bodyLarge?.color,
                        ),
                      ),
                    );
                  }

                  final allHabits = snapshot.data!.docs;

                  final pendingHabits = allHabits.where((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    final completions =
                    data['completions'] as Map<String, dynamic>?;
                    return completions == null ||
                        completions[todayDateFormatted] != true;
                  }).toList();

                  if (pendingHabits.isEmpty) {
                    return Center(
                      child: Text(
                        'No pending habits for today.',
                        style: GoogleFonts.poppins(
                          color: Theme.of(context).textTheme.bodyLarge?.color,
                        ),
                      ),
                    );
                  }

                  return ListView.builder(
                    itemCount: pendingHabits.length,
                    itemBuilder: (context, index) {
                      final doc = pendingHabits[index];
                      final data = doc.data() as Map<String, dynamic>;

                      return FutureBuilder<String>(
                        future: safelyDecrypt(data['name']),
                        builder: (context, decryptedSnapshot) {
                          if (decryptedSnapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const ListTile(title: Text("Decrypting..."));
                          }

                          final decryptedName =
                              decryptedSnapshot.data ?? 'Unnamed';

                          return Card(
                            elevation: 4,
                            margin: const EdgeInsets.symmetric(vertical: 8),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: Colors.pinkAccent,
                                child: Text(
                                  '${index + 1}',
                                  style: GoogleFonts.poppins(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              title: Text(
                                decryptedName,
                                style: GoogleFonts.poppins(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Theme.of(context)
                                      .textTheme
                                      .titleLarge
                                      ?.color,
                                ),
                              ),
                              trailing: const Icon(
                                Icons.arrow_forward,
                                color: Colors.pinkAccent,
                              ),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => HabitViewPage(
                                      habitId: doc.id,
                                      habitName: decryptedName,
                                    ),
                                  ),
                                );
                              },
                            ),
                          );
                        },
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
