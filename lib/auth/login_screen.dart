import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:certif/auth/signup_screen.dart';
import 'package:certif/forget_password_screen.dart';
import 'package:certif/widgets/custom_text_field.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../admin/main_screen_admin.dart';
import '../main_screen.dart';
import '../models/user_model.dart';
import '../user_notifier.dart';


class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final FocusNode _emailFocusNode = FocusNode();
  final FocusNode _passwordFocusNode = FocusNode();


  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }
  Future<UserModel> getUserDetails() async{
    final credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
      email: emailController.text.trim(),
      password: passwordController.text,
    );
    final userDoc = await FirebaseFirestore.instance
        .collection('users')
        .doc(credential.user!.uid)
        .get();
    final user = UserModel.fromFirestore(userDoc);
    return user;
  }

  Future<void> _handleLogin() async {
    FocusManager.instance.primaryFocus?.unfocus();

    if (!_formKey.currentState!.validate()) return;
    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: CircularProgressIndicator(color: Colors.blueAccent),
        ),
      );

      final credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text,
      );

      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        Navigator.of(context).pop();
        _showGenericError();
        return;
      }


      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      if (!userDoc.exists) {
        Navigator.of(context).pop();
        _showGenericError();
        return;
      }

      final role = userDoc.data()?['role'] ?? 'user';
      print("ROLE: $role");
      print("User UID: ${user.uid}");

      if (role == 'admin') {
        if (!mounted) return;
        Navigator.of(context).pop();
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => MainScreenAdmin()),
        );
        return;
      }

      Navigator.of(context).pop();
      if (!mounted) return;

      if (credential.user!.emailVerified) {

        // Email is verified, proceed to MainScreen
        await ref.read(currentUserProvider.notifier).refreshUserData();

        // Get the user data to pass to MainScreen
        final userData = await getUserDetails();

        // Unsubscribe from all majors first (cleanup)
        await FirebaseMessaging.instance.unsubscribeFromTopic('GCR');
        await FirebaseMessaging.instance.unsubscribeFromTopic('GCP');
        await FirebaseMessaging.instance.unsubscribeFromTopic('GEA');
        await FirebaseMessaging.instance.unsubscribeFromTopic('GM');
        await FirebaseMessaging.instance.unsubscribeFromTopic('GCV');

        // Subscribe to their current major's topic
        if (userData.major.isNotEmpty) {
          await FirebaseMessaging.instance.subscribeToTopic(userData.major);
          print("--------------------------------------");
          print("Subscribed to topic: ${userData.major}");
          print("--------------------------------------");
        }

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (BuildContext context) {
              return MainScreen(userName: userData.name, major: userData.major);
            },
          ),
        );
      } else {
        if (!mounted) return;
        _showVerificationDialog();
      }
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      Navigator.of(context).pop();
      _showAuthError(e);
    } catch (e) {
      if (!mounted) return;
      Navigator.of(context).pop();
      _showGenericError();
    }
  }
  void _showVerificationDialog() {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.info,
      title: 'Verification',
      desc: 'Veuillez vérifier votre compte.',
      dialogBackgroundColor: const Color(0xFFf5f5f5),
    ).show();
  }

  void _showAuthError(FirebaseAuthException e) {
    final message = switch (e.code) {
      'user-not-found' => 'Aucun compte trouvé avec cet e-mail.',
      'wrong-password' => 'Mot de passe incorrect. Veuillez réessayer.',
      'invalid-email' => 'L’adresse e-mail n’est pas valide.',
      'invalid-credential' => 'E-mail ou mot de passe invalide.',
      'user-disabled' => 'Ce compte a été désactivé.',
      'too-many-requests' => 'Trop de tentatives. Veuillez réessayer plus tard.',
      _ => 'Authentication failed',
    };

    AwesomeDialog(
      context: context,
      dialogType: DialogType.error,
      title: 'Error',
      desc: message,
      dialogBackgroundColor: const Color(0xFFf5f5f5),
    ).show();
  }

  void _showGenericError() {
    if (!mounted) return;
    AwesomeDialog(
      context: context,
      dialogType: DialogType.error,
      title: 'Error',
      desc: 'An unexpected error occurred. Please try again.',
      dialogBackgroundColor: const Color(0xFFf5f5f5),
    ).show();
    return;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        backgroundColor: Color(0xFFf5f5f5),
        resizeToAvoidBottomInset: true,
        body: Form(
          key: _formKey,
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 65),
                // Center(
                //   child: ClipOval(
                //     child: Image.asset(
                //       'assets/images/centre.png',
                //       width: 110,
                //       height: 110,
                //     ),
                //   ),
                // ),
                Center(
                  child: ClipOval(
                    child: Image.asset(
                      'assets/images/quality.png',
                      width: 110,
                      height: 110,
                    ),
                  ),
                ),
                const SizedBox(height: 40),
                const Center(
                  child: Text(
                    "Connectez-vous",
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 29),
                  ),
                ),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.all(25),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Email",
                        style: TextStyle(
                          fontWeight: FontWeight.w300,
                          fontSize: 20,
                        ),
                      ),
                      const SizedBox(height: 12),
                      CustomTextField(
                        hintText: "ahmed@gmail.com",
                        controller: emailController,
                        focusNode: _emailFocusNode,
                        textInputAction: TextInputAction.next,
                        onFieldSubmitted: (_) =>
                            _passwordFocusNode.requestFocus(),
                        validator: (value) {
                          if (value?.trim().isEmpty ?? true) {
                            return "Veuillez remplir ce champ";
                          }
                          if (!value!.contains('@')) {
                            return "Adresse e-mail invalide";
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        "Mot de passe",
                        style: TextStyle(
                          fontWeight: FontWeight.w300,
                          fontSize: 20,
                        ),
                      ),
                      const SizedBox(height: 14),
                      CustomTextField(
                        hintText: "*********",
                        controller: passwordController,
                        focusNode: _passwordFocusNode,
                        clearText: true,
                        textInputAction: TextInputAction.done,
                        validator: (value) {
                          if (value?.trim().isEmpty ?? true) {
                            return "Veuillez remplir ce champ";
                          }
                          return null;
                        },
                      ),
                      Align(
                        alignment: Alignment.topRight,
                        child: TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ForgetPasswordScreen(),
                              ),
                            );
                          },
                          child: Text(
                            "Mot de passe oublié?",
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _handleLogin,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF00B140),
                            foregroundColor: Colors.white,
                            minimumSize: const Size.fromHeight(50),
                          ),
                          child: const Text(
                            "Se connecter",
                            style: TextStyle(fontSize: 20),
                          ),
                        ),
                      ),
                      const SizedBox(height: 40),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            "Pas encore de compte?",
                            style: TextStyle(
                              color: Color(0xFF888888),
                              fontSize: 18,
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => SignupScreen(),
                                ),
                              );
                            },
                            style: TextButton.styleFrom(
                              foregroundColor: Color(0xFF00B140),
                            ),
                            child: Text(
                              "S’inscrire",
                              style: TextStyle(fontSize: 18),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}