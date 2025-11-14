import 'package:cloud_firestore/cloud_firestore.dart';

class CertModel {
  final String id;
  final String name;
  final String description;
  final String provider;
  final String level;
  final String? examDate;
  final String? registrationLink;
  final List<String> targetFilieres;
  final Timestamp createdAt;

  CertModel({
    required this.id,
    required this.name,
    required this.description,
    required this.provider,
    required this.level,
    this.examDate,
    this.registrationLink,
    required this.targetFilieres,
    required this.createdAt,
  });

  // Convert to Firestore Map
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'provider': provider,
      'level': level,
      'examDate': examDate,
      'registrationLink': registrationLink,
      'targetFilieres': targetFilieres,
      'createdAt': FieldValue.serverTimestamp(),  // Server handles this
    };
  }
}