import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:certif/widgets/custom_text_field.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'auth/login_screen.dart';

class ForgetPasswordScreen extends StatelessWidget {
  ForgetPasswordScreen({super.key});

  TextEditingController emailController = TextEditingController();
  final GlobalKey<FormState> _key = GlobalKey();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: ()=>FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        appBar: AppBar(backgroundColor: const Color(0xFFf5f5f5)),
        resizeToAvoidBottomInset: true,
        backgroundColor: Color(0xFFf5f5f5),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Form(
            key: _key,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Text(
                    "Mot de passe oublié",
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 29),
                  ),
                ),
                const SizedBox(height: 20),
                Text("Email", style: TextStyle(fontWeight: FontWeight.w300, fontSize: 20)),
                const SizedBox(height: 14),
                CustomTextField(
                  hintText: "sara@gmail.com",
                  controller: emailController,
                  validator: (String? value) {
                    if (value?.trim().isEmpty ?? false) {
                      return "Veuillez remplir ce champ";
                    }
                    if (!value!.contains('@')) {
                      return "Adresse e-mail invalide";
                    }
                  },
                ),
                const SizedBox(height: 19),
                ElevatedButton(
                  onPressed: () async {
                    if (_key.currentState!.validate()) {
                      FocusManager.instance.primaryFocus?.unfocus();
                      try {
                        showDialog(
                          context: context,
                          barrierDismissible: false,
                          builder: (context) => Center(child: CircularProgressIndicator()),
                        );

                        await FirebaseAuth.instance.sendPasswordResetEmail(
                          email: emailController.text.trim(),
                        );
                        Navigator.of(context).pop();

                        AwesomeDialog(
                          context: context,
                          dialogType: DialogType.success,
                          animType: AnimType.rightSlide,
                          title: 'Succès',
                          desc: 'E-mail de réinitialisation du mot de passe envoyé à ${emailController.text}',
                          dialogBackgroundColor: const Color(0xFFf5f5f5),
                          btnOkOnPress: () {
                            Navigator.of(context).pushNamedAndRemoveUntil("login", (Route<dynamic> route) => false);
                          },
                        ).show().then((_){
                          Navigator.of(context).pushNamedAndRemoveUntil("login", (Route<dynamic> route) => false);

                        });
                      }  catch (e) {
                        if(Navigator.of(context).canPop()){
                          Navigator.of(context).pop();
                        }
                        AwesomeDialog(
                          context: context,
                          dialogType: DialogType.error,
                          animType: AnimType.rightSlide,
                          title: 'Erreur',
                          desc: 'Veuillez vérifier votre e-mail',
                          dialogBackgroundColor: const Color(0xFFf5f5f5),
                          btnOkOnPress: () {
                            Navigator.of(context).pushReplacementNamed("login");
                          },
                        ).show();
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFF00B140),
                    foregroundColor: Colors.white,
                    minimumSize: Size(double.infinity, 50),
                  ),
                  child: Text("Suivant"),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}