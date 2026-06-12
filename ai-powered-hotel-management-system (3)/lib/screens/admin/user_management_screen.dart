import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class UserManagementScreen extends StatelessWidget {
  const UserManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Demonstration Users List (as Firebase Service is clean but user roles can expand)
    final List<Map<String, String>> demoUsers = [
      {'name': 'Siddu Jakkula', 'email': 'siddujakkula7@gmail.com', 'role': 'Hotel Manager'},
      {'name': 'Eleanor Vance', 'email': 'eleanor@vance.com', 'role': 'Guest User'},
      {'name': 'Julian Caine', 'email': 'julian@caine.com', 'role': 'Guest User'},
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text("Premium User Accounts")),
      body: ListView.builder(
        itemCount: demoUsers.length,
        itemBuilder: (context, index) {
          final u = demoUsers[index];
          return Card(
            color: AppColors.cardBg,
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: AppColors.primary,
                child: Icon(Icons.person, color: Colors.black),
              ),
              title: Text(u['name']!, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text("${u['email']!} | Role: ${u['role']!}"),
              trailing: const Icon(Icons.verified, color: AppColors.primary, size: 20),
            ),
          );
        },
      ),
    );
  }
}
