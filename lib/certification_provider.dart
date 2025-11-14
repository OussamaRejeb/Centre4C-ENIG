import 'package:certif/user_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'models/cert_model.dart';

final certificationsProvider = AsyncNotifierProvider<CertificationsNotifier, List<CertModel>>(() {
  return CertificationsNotifier();
});

class CertificationsNotifier extends AsyncNotifier<List<CertModel>> {
  @override
  Future<List<CertModel>> build() async {
    return await _fetchCertifications();
  }

  Future<List<CertModel>> _fetchCertifications() async {
    final currentUser = ref.read(currentUserProvider).value;
    final currentMajor = currentUser?.major;

    if (currentMajor == null) return [];

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('certifications')
          .where('targetFilieres', arrayContains: currentMajor)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs.map((doc) {
        return CertModel(
          id: doc.id,
          name: doc['name'] ?? '',
          description: doc['description'] ?? '',
          provider: doc['provider'] ?? '',
          level: doc['level'] ?? '',
          examDate: doc['examDate'],
          registrationLink: doc['registrationLink'],
          targetFilieres: List<String>.from(doc['targetFilieres'] ?? []),
          createdAt: doc['createdAt'] ?? Timestamp.now(),
        );
      }).toList();
    } catch (e) {
      throw Exception('Failed to load certifications: $e');
    }
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _fetchCertifications());
  }
}