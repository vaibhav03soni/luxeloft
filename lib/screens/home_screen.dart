import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/auth_service.dart';
import 'login_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = AuthService();
    final user = auth.currentUser;

    if (user == null) {
      return const Scaffold(body: Center(child: Text("No user found")));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Home"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await auth.signOut();
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              );
            },
          )
        ],
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance.collection("users").doc(user.uid).snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final data = snapshot.data!.data() as Map<String, dynamic>;
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (data["photoUrl"] != null && data["photoUrl"].toString().isNotEmpty)
                  CircleAvatar(
                    backgroundImage: NetworkImage(data["photoUrl"]),
                    radius: 40,
                  ),
                const SizedBox(height: 12),
                Text("Hello, ${data["name"] ?? "User"}",
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                Text("Email: ${data["email"] ?? ""}"),
                Text("Phone: ${data["phone"] ?? ""}"),
              ],
            ),
          );
        },
      ),
    );
  }
}
