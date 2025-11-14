import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String id;
  final String name;
  final String email;
  final String major;
  final String role;
  final Timestamp? createdAt;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.major,
    required this.role,
    this.createdAt,
  });

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return UserModel(
      id: data['id'] ?? '',
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      major: data['major'] ?? 'GCR',
      createdAt: data['createdAt'] ?? "",
      role: data['role'] ?? '',
    );
  }

  //This method is to be used later for better Optimization in the signup_screen.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'major': major,
      'role': role,
      'createdAt': FieldValue.serverTimestamp(),  // Server handles this
    };
  }

}
