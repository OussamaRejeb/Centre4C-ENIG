import 'package:certif/admin/admin_certifications_screen.dart';
import 'package:certif/auth/login_screen.dart';
import 'package:certif/auth/signup_screen.dart';
import 'package:certif/main_screen.dart';
import 'package:certif/services/notification_helper.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'admin/main_screen_admin.dart';
import 'anouncment_provider.dart';
import 'certification_provider.dart';
import 'notifications_handler.dart';
import 'user_notifier.dart';

@pragma('vm:entry-point')
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  await NotificationHandler.initialize(
      onOpen: () {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          final container = ProviderScope.containerOf(NotificationHandler.navigatorKey.currentContext!);
          container.read(currentUserProvider.notifier).refreshUserData();
          container.read(certificationsProvider.notifier).refresh();
          container.read(announcementsProvider.notifier).refresh();
        });
      }
  );

  NotificationService.debugTestAuth();
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  @override
  void initState() {
    super.initState();
    FirebaseAuth.instance.authStateChanges().listen((User? user) {
      if (user == null) {
        print('User is currently signed out!');
      } else {
        print('User is signed in!');
        if (NotificationHandler.fromNotification) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            ref.refresh(certificationsProvider);
            ref.refresh(announcementsProvider);
          });
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(currentUserProvider);

    return MaterialApp(
      navigatorKey: NotificationHandler.navigatorKey,
      debugShowCheckedModeBanner: false,
      home: userAsync.when(
        data: (user){
          if (user != null && !FirebaseAuth.instance.currentUser!.emailVerified){
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          if (user != null && FirebaseAuth.instance.currentUser?.emailVerified == true) {
            return MainScreen(
              userName: user.name,
              fromNotification: NotificationHandler.fromNotification,
            );
          } else {

            return LoginScreen();
          }
        },
        loading: () => const Scaffold(
          backgroundColor: Color(0xFFf5f5f5),
          body: Center(child: CircularProgressIndicator()),
        ),
        error: (error, stack) => LoginScreen(),
      ),
      routes: {
        '/mainScreen': (context) => MainScreen(fromNotification: NotificationHandler.fromNotification),
        "login": (context) => LoginScreen(),
        "signup": (context) => SignupScreen(),
        "mainScreen": (context) => MainScreen(fromNotification: NotificationHandler.fromNotification),
        "adminScreen": (context) => MainScreenAdmin(),
        "adminCertsScreen": (context) => AdminCertificationsScreen(),
      },
      theme: ThemeData(
        splashFactory: NoSplash.splashFactory,
        bottomNavigationBarTheme: BottomNavigationBarThemeData(
          type: BottomNavigationBarType.fixed,
          selectedItemColor: Colors.black,
          unselectedItemColor: Colors.grey,
        ),
      ),
    );
  }
}