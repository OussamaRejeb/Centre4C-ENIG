import 'package:certif/user_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'models/anonce_model.dart';

final announcementsProvider = AsyncNotifierProvider<AnnouncementsNotifier, List<AnonceModel>>(() {
  return AnnouncementsNotifier();
});

class AnnouncementsNotifier extends AsyncNotifier<List<AnonceModel>> {
  @override
  Future<List<AnonceModel>> build() async {
    return await _fetchAnnouncements();
  }

  Future<List<AnonceModel>> _fetchAnnouncements() async {
    final currentUser = ref.read(currentUserProvider).value;
    final currentMajor = currentUser?.major;

    if (currentMajor == null) return [];

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('announcements')
          .where('targetFilieres', arrayContains: currentMajor)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs.map((doc) {
        return AnonceModel(
          id: doc.id,
          titre: doc['name'] ?? '',
          message: doc['message'] ?? '',
          annonceDate: doc['annonceDate'],
          lieu: doc['place'],
          registrationLink: doc['registrationLink'],
          targetFilieres: List<String>.from(doc['targetFilieres'] ?? []),
          createdAt: doc['createdAt'] ?? Timestamp.now(),
        );
      }).toList();
    } catch (e) {
      throw Exception('Failed to load announcements: $e');
    }
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _fetchAnnouncements());
  }
}