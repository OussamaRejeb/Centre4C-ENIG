import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:certif/auth/login_screen.dart';
import 'package:certif/models/user_model.dart';
import 'package:certif/widgets/custom_text_field.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final nameController = TextEditingController();
  final cinController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final passwordConfirmController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool isChecked = false;
  String selectedFiliere = 'GCR';
  String? major;

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    passwordConfirmController.dispose();
    super.dispose();
  }

  CollectionReference users = FirebaseFirestore.instance.collection('users');


  Future<void> addUser() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      await users.doc(user.uid).set({
        "id": cinController.text,
        "name": nameController.text,
        "email": user.email!,
        "major": major!,
        "role": "user",
        "uid": user.uid,
        "createdAt": Timestamp.now(),
      });

      print("User Added with ID: ${user.uid}");

      if (major != null) {
        await FirebaseMessaging.instance.subscribeToTopic(major!);
      }
    } catch (e) {
      print("Failed to add user: $e");
      rethrow;
    }
  }
  Future<void> _handleSignup() async {
    FocusManager.instance.primaryFocus?.unfocus();
    if (!_formKey.currentState!.validate()) {
      return;
    }
    if (major == null) {
      AwesomeDialog(
        context: context,
        dialogType: DialogType.error,
        title: 'Erreur',
        desc: 'Choisir votre filiere !',
        dialogBackgroundColor: const Color(0xFFf5f5f5),
      ).show();
      return;
    }
    if (!isChecked) {
      AwesomeDialog(
        context: context,
        dialogType: DialogType.error,
        title: 'Erreur',
        desc:
        'Pour continuer, veuillez accepter les Conditions et la Politique.',
        dialogBackgroundColor: const Color(0xFFf5f5f5),
      ).show();
      return;
    }

    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      final credential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text,
      );

      await credential.user!.sendEmailVerification();
      await addUser();
      await FirebaseAuth.instance.signOut();

      if (!mounted) return;
      Navigator.of(context).pop();
      await AwesomeDialog(
        context: context,
        dialogType: DialogType.success,
        title: 'Succès',
        desc: 'E-mail de vérification envoyé à ${emailController.text}',
        dialogBackgroundColor: const Color(0xFFf5f5f5),
        autoHide: const Duration(seconds: 5),
      ).show().then((_) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const LoginScreen()),
              (Route<dynamic> route) => false,
        );
      });
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const LoginScreen()),
            (Route<dynamic> route) => false,
      ); // Navigator.of(context).pushReplacementNamed("login");
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      Navigator.of(context).pop();

      String errorMessage;
      switch (e.code) {
        case 'weak-password':
          errorMessage = 'Le mot de passe fourni est trop faible.';
          break;
        case 'email-already-in-use':
          errorMessage = 'Un compte existe déjà pour cet e-mail.';
          break;
        default:
          errorMessage = 'Échec de l’inscription. Veuillez réessayer.';
      }

      AwesomeDialog(
        context: context,
        dialogType: DialogType.error,
        title: 'Erreur',
        desc: errorMessage,
        dialogBackgroundColor: const Color(0xFFf5f5f5),
      ).show();
    } catch (e) {
      if (!mounted) return;
      Navigator.of(context).pop();
      debugPrint('Signup error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        backgroundColor: const Color(0xFFf5f5f5),
        appBar: AppBar(backgroundColor: const Color(0xFFf5f5f5)),
        body: Padding(
          padding: const EdgeInsets.all(25),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Créez votre compte",
                    style: TextStyle(fontSize: 27, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 10),
                  // Name Field
                  const Text(
                    "Nom Complet",
                    style: TextStyle(fontWeight: FontWeight.w300, fontSize: 20),
                  ),
                  const SizedBox(height: 12),
                  CustomTextField(
                    hintText: "Sarah Khaled",
                    controller: nameController,
                    validator: (value) => value?.trim().isEmpty ?? true
                        ? "Veuillez remplir ce champ"
                        : null,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    "Numéro Télephone",
                    style: TextStyle(fontWeight: FontWeight.w300, fontSize: 20),
                  ),
                  const SizedBox(height: 12),
                  CustomTextField(
                    hintText: "12345678",
                    controller: cinController,
                    validator: (value) {
                      if (value?.trim().isEmpty ?? false) {
                        return "Veuillez remplir ce champ";
                      }
                      if (value != null && RegExp(r'[^0-9]').hasMatch(value)) {
                        return "Le nom ne doit contenir que des chiffres";
                      }
                      if (value != null && value.length != 8) {
                        return "Veuillez saisir un numéro CIN valide";
                      }
                    },
                  ),
                  const SizedBox(height: 13),
                  const Text(
                    "Email",
                    style: TextStyle(fontWeight: FontWeight.w300, fontSize: 20),
                  ),
                  const SizedBox(height: 9),
                  CustomTextField(
                    hintText: "sarahkhaled@gmail.com",
                    controller: emailController,
                    validator: (value) {
                      if (value?.trim().isEmpty ?? true)
                        return "Veuillez remplir ce champ";
                      if (!value!.contains('@'))
                        return "Adresse e-mail invalide";
                      return null;
                    },
                  ),
                  const SizedBox(height: 9),
                  const Text(
                    "Mot de passe",
                    style: TextStyle(fontWeight: FontWeight.w300, fontSize: 20),
                  ),
                  const SizedBox(height: 11),
                  CustomTextField(
                    hintText: "*************",
                    controller: passwordController,
                    clearText: true,
                    validator: (value) => value?.trim().isEmpty ?? true
                        ? "Veuillez remplir ce champ"
                        : null,
                  ),
                  const SizedBox(height: 15),
                  const Text(
                    "Confirmer le mot de passe",
                    style: TextStyle(fontWeight: FontWeight.w300, fontSize: 20),
                  ),
                  const SizedBox(height: 11),
                  CustomTextField(
                    hintText: "*************",
                    controller: passwordConfirmController,
                    clearText: true,
                    validator: (value) {
                      if (value?.trim().isEmpty ?? true)
                        return "Veuillez remplir ce champ";
                      if (value != passwordController.text)
                        return "Les mots de passe ne correspondent pas.";
                      return null;
                    },
                  ),
                  const SizedBox(height: 8),
                  const Text("Sélectionnez votre filière"),
                  const SizedBox(height: 8),
                  Center(
                    child: ElevatedButton(
                      style: ButtonStyle(
                        backgroundColor: WidgetStateProperty.all(
                          Color(0xFFE3F2FD),
                        ),
                        foregroundColor: WidgetStateProperty.all(
                          Color(0xFF0D47A1),
                        ),
                      ),
                      onPressed: () async {
                        FocusManager.instance.primaryFocus?.unfocus();
                        final selected = await _showTransportationDialog(
                          context,
                        );
                        if (selected != null) {
                          setState(() {
                            major = selected;
                          });
                        }
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(major ?? "Choisir Filiere"),
                          Icon(Icons.arrow_downward),
                        ],
                      ),
                    ),
                  ),
                  // Terms Checkbox
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Checkbox(
                        value: isChecked,
                        onChanged: (value) =>
                            setState(() => isChecked = value!),
                        activeColor: Colors.green,
                      ),
                      Row(
                        children: [
                          Text("Jaccepte les"),
                          TextButton(
                            onPressed: () {
                              _showConditionsAndPolitcs(context);
                            },
                            child: Transform.translate(
                              offset: Offset(-8, 0),
                              child: Text(
                                "Termes.",
                                style: TextStyle(color: Colors.green),
                              ),
                            ),
                          ),
                        ],
                      ),
                      // const Text("J’accepte les Conditions et la Politique"),
                    ],
                  ),
                  // Sign Up Button
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _handleSignup,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF00B140),
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(50),
                      ),
                      child: const Text(
                        "S’inscrire",
                        style: TextStyle(fontSize: 20),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        "Déjà inscrit?",
                        style: TextStyle(
                          color: Color(0xFF888888),
                          fontSize: 18,
                        ),
                      ),
                      TextButton(
                        onPressed: () =>
                            Navigator.of(context).pushAndRemoveUntil(
                              MaterialPageRoute(
                                builder: (BuildContext context) {
                                  return const LoginScreen();
                                },
                              ),
                                  (Route<dynamic> route) => false,
                            ),
                        style: TextButton.styleFrom(
                          foregroundColor: const Color(0xFF00B140),
                        ),
                        child: const Text(
                          "Se connecter",
                          style: TextStyle(fontSize: 18),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<String?> _showTransportationDialog(BuildContext context) async {
    return await showDialog<String>(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildOptionItem(context, 'GCR'),
                const Divider(height: 1),
                _buildOptionItem(context, 'GCP'),
                const Divider(height: 1),
                _buildOptionItem(context, 'GEA'),
                const Divider(height: 1),
                _buildOptionItem(context, 'GM'),
                const Divider(height: 1),
                _buildOptionItem(context, 'GCV'),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildOptionItem(
      BuildContext context,
      String text, {
        bool isSelected = false,
      }) {
    return ListTile(
      title: Text(
        text,
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      onTap: () {
        setState(() {
          major = text;
        });
        return Navigator.pop(context, text);
      },
    );
  }

  _showConditionsAndPolitcs(BuildContext context) {
    return showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFFf5f5f5),
          title: const Center(child: Text("Conditions & Politiques")),
          content: SingleChildScrollView(
            child: Column(
              children: [
                Text(
                  "1. Conditions d’utilisation",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
                Text(
                  "- L’application est mise à disposition gratuitement pour les étudiants de l’ENIG a fin de faciliter l’accès aux informations, annonces et certifications.",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w400),
                ),
                SizedBox(height: 10),
                Text(
                  "- L’utilisateur s’engage à fournir des informations exactes lors de son inscription et à ne pas usurper l’identité d’autrui.",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w400),
                ),
                SizedBox(height: 10),
                Text(
                  "- Toute tentative de mauvaise utilisation (fraude, diffusion de fausses informations, intrusion non autorisée) pourra entraîner la suspension du compte.",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w400),
                ),
                SizedBox(height: 10),
                Text(
                  "2. Politique de confidentialité",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
                SizedBox(height: 10),
                Text(
                  "- Les données personnelles collectées (nom, prénom, email, filière, etc.) sont utilisées uniquement pour la gestion des inscriptions, la communication avec les étudiants et l’organisation des certifications.",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w400),
                ),
                SizedBox(height: 10),
                Text(
                  "- L’utilisateur peut demander la suppression de son compte et de ses données en contactant l’administrateur.",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w400),
                ),
                SizedBox(height: 10),
                Text(
                  "- Les informations sont stockées de manière sécurisée et accessibles uniquement par l’administrateur.",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w400),
                ),
                SizedBox(height: 10),
                Text(
                  "En cochant « J’accepte les termes », l’utilisateur reconnaît avoir lu et compris les présentes règles, et accepte leur application.",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                SizedBox(height: 10),
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: Text("Daccord"),
                  style: ButtonStyle(
                    backgroundColor: WidgetStateProperty.all(Colors.red),
                    foregroundColor: WidgetStateProperty.all(Colors.white),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}