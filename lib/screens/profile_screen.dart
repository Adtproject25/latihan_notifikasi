import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('Pengguna belum login')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Profil Pengguna')),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = snapshot.data?.data() ?? {};

          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Center(
                  child:
                      Icon(Icons.account_circle, size: 90, color: Colors.blue),
                ),
                const SizedBox(height: 25),
                Text('Nama: ${data['name'] ?? '-'}'),
                const SizedBox(height: 12),
                Text('Email: ${user.email ?? '-'}'),
                const SizedBox(height: 12),
                Text('UID: ${user.uid}'),
              ],
            ),
          );
        },
      ),
    );
  }
}
