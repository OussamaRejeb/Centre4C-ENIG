import 'package:cloud_firestore/cloud_firestore.dart';

class NotifModel{
  final String notif;
  final String title;
  final Timestamp createdAt;
  final bool isRead;
  final List<String> targetFilieres;

  NotifModel({
    required this.notif,
    required this.title,
    required this.createdAt,
    required this.isRead,
    required this.targetFilieres,
});
  Map<String, dynamic> toMap(){
    return {
      "notification": notif,
      "titre":title,
      "isRead": isRead,
      "createdAt": createdAt,
      "targetFilieres": targetFilieres,
    };
  }
}
