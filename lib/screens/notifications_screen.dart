import 'package:certif/widgets/notification_widget.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key, required this.major});

  final String? major;

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  //int count = 0;
  Stream<QuerySnapshot> getStream() {
    return FirebaseFirestore.instance
        .collection("Notifications")
        .orderBy("createdAt", descending: true)
        .where('targetFilieres', arrayContains: widget.major)
        .limit(5)
        .snapshots();
  }

  // Simple function to check if notification is "unread" (newer than 24 hours)
  bool isNotificationUnread(Timestamp createdAt) {
    final now = DateTime.now();
    final notificationTime = createdAt.toDate();
    final difference = now.difference(notificationTime);

    // Return true if notification is less than 24 hours old
    return difference.inHours < 8;
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Notifications"),
        backgroundColor: const Color(0xFFf5f5f5),
      ),
      backgroundColor: const Color(0xFFf5f5f5),
      body: StreamBuilder<QuerySnapshot>(
        stream: getStream(),
        builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('Pas de Notifications'));
          }

          // Calculate count and save it
          final notifications = snapshot.data!.docs;
          int count = 0;

          for (final doc in notifications) {
            final createdAt = doc["createdAt"] as Timestamp;
            final isUnread = isNotificationUnread(createdAt);
            if (isUnread) {
              count++;
            }
          }

          // Save to SharedPreferences
          _saveUnreadCount(count);

          return ListView.builder(
            itemCount: notifications.length,
            itemBuilder: (context, index) {
              final doc = notifications[index];
              final createdAt = doc["createdAt"] as Timestamp;
              final isUnread = isNotificationUnread(createdAt);

              return NotificationWidget(
                notif: doc["notification"]?.toString() ?? "",
                title: doc["titre"]?.toString() ?? "",
                isRead: !isUnread,
                createdAt: createdAt.toDate(),
                onTap: () {
                  // Future reference for optimization
                },
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _saveUnreadCount(int count) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('unread_notifications_count', count);
    } catch (e) {
      print('Error saving count: $e');
    }
  }


}