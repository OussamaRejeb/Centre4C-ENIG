import 'package:cloud_firestore/cloud_firestore.dart';

class AnonceModel {
  final String id;
  final String titre;
  final String message;
  final String? annonceDate;
  final String? lieu;
  final String? registrationLink;
  final List<String> targetFilieres;
  final Timestamp createdAt;

  AnonceModel({
    required this.id,
    required this.titre,
    required this.message,
    this.annonceDate,
    this.lieu,
    this.registrationLink,
    required this.targetFilieres,
    required this.createdAt,
  });

  // Convert to Firestore Map
  Map<String, dynamic> toMap() {
    return {
      'name': titre,
      'message': message,
      'annonceDate': annonceDate,
      'place': lieu,
      'registrationLink': registrationLink,
      'targetFilieres': targetFilieres,
      'createdAt': FieldValue.serverTimestamp(),  // Server handles this
    };
  }
}