import 'package:certif/widgets/custom_text_field.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ContactScreen extends StatefulWidget {
  ContactScreen({super.key});

  @override
  State<ContactScreen> createState() => _ContactScreenState();
}

class _ContactScreenState extends State<ContactScreen> {
  // Use a getter to safely handle null user
  String get userEmail =>
      FirebaseAuth.instance.currentUser?.email ?? 'No email available';

  TextEditingController emailController = TextEditingController();

  TextEditingController descriptionController = TextEditingController();

  TextEditingController subjectController = TextEditingController();
  GlobalKey<FormState> _key = GlobalKey();

  void dispose() {
    emailController.dispose();
    subjectController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _key,
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        backgroundColor: Color(0xFFf5f5f5),
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 10),
                Text(
                  "Contact Us",
                  style: TextStyle(fontSize: 30, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 10),

                Text(
                  "Email",
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),
                CustomTextField(
                  readOnly: true,
                  hintText: userEmail,
                  controller: emailController,
                ),
                const SizedBox(height: 10),
                Text(
                  "Subject",
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 10),
                CustomTextField(
                  hintText: "certifications",
                  controller: subjectController,
                  validator: (value) {
                    if (value?.trim().isEmpty ?? false) {
                      return "Veuillez remplir ce champ";
                    }
                  },
                ),
                const SizedBox(height: 10),
                Text(
                  "Description",
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 15),
                CustomTextField(
                  hintText: "Sujet",
                  controller: descriptionController,
                  maxLines: 5,
                  validator: (value) {
                    if (value?.trim().isEmpty ?? false) {
                      return "Veuillez remplir ce champ";
                    }
                  },
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () {
                    if (_key.currentState!.validate()) {
                      print("bla");
                    }
                  },
                  child: Text("Envoyer"),
                  style: ButtonStyle(
                    backgroundColor: WidgetStateProperty.all(Color(0xFF0D47A1)),
                    foregroundColor: WidgetStateProperty.all(Colors.white),
                    fixedSize: WidgetStateProperty.all(
                      Size(MediaQuery.of(context).size.width, 20),
                    ),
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
