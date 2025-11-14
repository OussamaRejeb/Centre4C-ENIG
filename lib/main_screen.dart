import 'package:certif/screens/anouncments_screen.dart';
import 'package:certif/screens/home_screen.dart';
import 'package:certif/screens/notifications_screen.dart';
import 'package:certif/screens/profile_screen.dart';
import 'package:certif/user_notifier.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'anouncment_provider.dart';
import 'auth/login_screen.dart';
import 'certification_provider.dart';

class MainScreen extends ConsumerStatefulWidget {
  MainScreen({
    super.key,
    this.userName,
    this.major,
    this.fromNotification = false,
  });

  final String? userName;
  final String? major;
  final bool fromNotification;

  @override
  ConsumerState<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends ConsumerState<MainScreen> {
  late List<Widget> listScreens;
  int currentIndex = 0;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  @override
  void initState() {
    super.initState();
    listScreens = [
      HomeScreen(major: widget.major, userName: widget.userName),
      AnouncmentsScreen(major: widget.major),
      NotificationsScreen(major: widget.major),
      ProfileScreen(),
    ];

    if (widget.fromNotification) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _refreshAllData();
      });
    }
  }

  Future<void> _refreshAllData() async {
    await ref.read(currentUserProvider.notifier).refreshUserData();
    await ref.read(certificationsProvider.notifier).refresh();
    await ref.read(announcementsProvider.notifier).refresh();
  }


  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(currentUserProvider);
    final currentUser = _auth.currentUser;

    if (currentUser == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.of(context).pushReplacementNamed("login");
      });
      return const Scaffold(
        backgroundColor: Color(0xFFf5f5f5),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final currentUserName = userAsync.when(
      data: (user) => user?.name ?? widget.userName ?? "user",
      loading: () => widget.userName ?? "user",
      error: (error, stack) => widget.userName ?? "user",
    );
    final currentMajor = userAsync.when(
      data: (user) => user?.major ?? widget.major ?? "null",
      loading: () => widget.major ?? "null",
      error: (error, stack) => widget.major ?? "null",
    );

    return Scaffold(
      backgroundColor: const Color(0xFFf5f5f5),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: const Color(0xFFf5f5f5),
        currentIndex: currentIndex,
        onTap: (int? index) async {
          setState(() => currentIndex = index ?? 0);
        },
        items: [
          BottomNavigationBarItem(
            icon: SvgPicture.asset(
              "assets/images/home.svg",
              colorFilter: ColorFilter.mode(
                currentIndex == 0 ? Colors.black : Colors.grey,
                BlendMode.srcIn,
              ),
            ),
            label: "Accueil",
          ),
          BottomNavigationBarItem(
            icon: SvgPicture.asset(
              "assets/images/announcement.svg",
              width: 30,
              colorFilter: ColorFilter.mode(
                currentIndex == 1 ? Colors.black : Colors.grey,
                BlendMode.srcIn,
              ),
            ),
            label: "Annonces",
          ),
          BottomNavigationBarItem(
            icon: FutureBuilder<int>(
              future: _getUnreadCount(),
              builder: (context, snapshot) {
                final count = snapshot.data ?? 0;
                return Stack(
                  children: [
                    const Icon(Icons.notifications_none),
                    if (count > 0)
                      Positioned(
                        right: 0,
                        top: -1,
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          constraints: const BoxConstraints(
                            minWidth: 14,
                            minHeight: 15
                          ),
                          child: Center(
                            child: Text(
                              count > 9 ? '9+' : '$count',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 10,
                              ),
                            ),
                          ),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.red[600],
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
            //icon: const Icon(Icons.notifications_none),
            label: "Notifications",
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.person_outline_rounded),
            label: "Profile",
          ),
        ],
      ),
      body: SafeArea(
        child: IndexedStack(
          index: currentIndex,
          children: [
            HomeScreen(major: currentMajor, userName: currentUserName),
            AnouncmentsScreen(major: currentMajor),
            NotificationsScreen(major: currentMajor),
            ProfileScreen(),
          ],
        ),
      ),
    );
  }

  Future<int> _getUnreadCount() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getInt('unread_notifications_count') ?? 0;
    } catch (e) {
      print('Error getting count: $e');
      return 0;
    }
  }
}