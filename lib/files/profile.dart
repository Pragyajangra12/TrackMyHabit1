import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:trackmyhabit2/files/welcomeScreen.dart';
import 'package:google_fonts/google_fonts.dart';

class ProfilePage extends StatelessWidget {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  ProfilePage({Key? key}) : super(key: key);

  Future<void> _signOut(BuildContext context) async {
    await _auth.signOut();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (context) =>
            WelcomeScreen(onToggleTheme: () {}, currentMode: ThemeMode.light),
      ),
          (route) => false,
    );
  }

  Future<DocumentSnapshot> _getOrCreateUserDocument(
      String userId, String? userEmail) async {
    final userDocRef = _firestore.collection('users').doc(userId);
    final docSnapshot = await userDocRef.get();

    if (!docSnapshot.exists) {
      await userDocRef.set({
        'name': userEmail?.split('@')[0] ?? 'New User',
      });
      return await userDocRef.get();
    }

    return docSnapshot;
  }

  @override
  Widget build(BuildContext context) {
    final String userId = _auth.currentUser?.uid ?? '';
    final String? userEmail = _auth.currentUser?.email;

    if (userId.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text('Profile', style: GoogleFonts.poppins(),),centerTitle: true,),
        body: Center(
          child: Text(
            'User not logged in',
            style: GoogleFonts.poppins(),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Profile',
            style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,

      ),
      body: FutureBuilder<DocumentSnapshot>(
        future: _getOrCreateUserDocument(userId, userEmail),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return Center(
              child: Text(
                'Failed to load profile',
                style: GoogleFonts.poppins(),
              ),
            );
          }

          final userData = snapshot.data!.data() as Map<String, dynamic>;
          final String name = (userData['name'] ?? '').toString();

          return Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.pinkAccent,
                  child: Text(
                    name.isNotEmpty ? name[0].toUpperCase() : '?',
                    style: GoogleFonts.poppins(
                      fontSize: 48,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  name.isNotEmpty ? name : 'No Name',
                  style: GoogleFonts.poppins(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  userEmail ?? 'No Email',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    color: Colors.grey[700],
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Welcome to your profile!',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    color: Colors.grey[600],
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 40),
                ElevatedButton.icon(
                  onPressed: () => _signOut(context),
                  icon: const Icon(Icons.logout),
                  label: Text('Logout', style: GoogleFonts.poppins()),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.pinkAccent,
                    minimumSize: const Size(double.infinity, 50),
                    textStyle: GoogleFonts.poppins(fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}


