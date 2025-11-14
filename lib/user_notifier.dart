import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'models/user_model.dart';

final currentUserProvider = AsyncNotifierProvider<UserNotifier, UserModel?>(() {
  return UserNotifier();
});

class UserNotifier extends AsyncNotifier<UserModel?> {
  @override
  Future<UserModel?> build() async {
    _setupAuthListener();
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return null;
    if (!user.emailVerified) return null;
    return _fetchUserData(user.uid);
  }

  Future<UserModel?> _fetchUserData(String uid) async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get();
      if (!doc.exists) return null;
      return UserModel.fromFirestore(doc);
    } catch (e) {
      throw Exception('Failed to load user data');
    }
  }

  void _setupAuthListener() {
    FirebaseAuth.instance.authStateChanges().listen((user) async {
      if (user == null) {
        state = AsyncData(null);
      } else {
        if (user.emailVerified) {
          state = await AsyncValue.guard(() => _fetchUserData(user.uid));
        } else {
          state = AsyncData(null);
        }
      }
    });
  }

  Future<void> refreshUserData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null && user.emailVerified) {
      state = await AsyncValue.guard(() => _fetchUserData(user.uid));
    } else {
      state = AsyncData(null);
    }
  }
}