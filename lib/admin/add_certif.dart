import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:certif/widgets/custom_text_field.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../models/cert_model.dart';
import '../models/notification_model.dart';
import '../services/notification_helper.dart';

class AddCertif extends StatefulWidget {
  const AddCertif({super.key});

  @override
  State<AddCertif> createState() => _AddCertifState();
}

class _AddCertifState extends State<AddCertif> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController orgranismeController = TextEditingController();
  final TextEditingController niveauController = TextEditingController();
  final TextEditingController dateController = TextEditingController();
  final TextEditingController URLController = TextEditingController();
  final GlobalKey<FormState> _key = GlobalKey();

  List<String> filieres = [];
  final List<String> allMajors = ['GCR', 'GCP', 'GEA', 'GM', 'GCV'];

  String? major;
  CollectionReference Certifications = FirebaseFirestore.instance.collection(
    'Certifications',
  );

  addNotif(String title) async {
    final notif = NotifModel(
      createdAt: Timestamp.now(),
      notif: "Une Nouvelle Certification",
      title: title,
      isRead: false,
      targetFilieres: filieres,
    );
    await FirebaseFirestore.instance
        .collection('Notifications')
        .add(notif.toMap());
  }

  Future<void> addCertif() async {
    FocusManager.instance.primaryFocus?.unfocus();
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );
    try {
      final cert = CertModel(
        id: '',
        // Firestore auto-generates
        name: nameController.text,
        description: descriptionController.text,
        provider: orgranismeController.text,
        level: niveauController.text,
        examDate: dateController.text.isEmpty ? null : dateController.text,
        registrationLink: URLController.text.isEmpty
            ? null
            : URLController.text,
        targetFilieres: filieres,
        createdAt: Timestamp.now(), // Will be overwritten by serverTimestamp
      );
      addNotif(nameController.text);
      await FirebaseFirestore.instance
          .collection('Certifications')
          .add(cert.toMap());
      for (String filiere in filieres) {
        try {
          await NotificationService.sendToTopic(
            filiere,
            title: "Nouvelle certification disponible",
            body: "${nameController.text}",
            route: '/mainScreen',
          );
        } catch (e) {
          debugPrint('Error sending notification to $filiere: $e');
        }
      }
      if (!mounted) return;
      Navigator.of(context).pop();

      AwesomeDialog(
        context: context,
        dialogType: DialogType.success,
        title: 'Succès',
        desc: 'Certification added!',
        dismissOnTouchOutside: true,
        dialogBackgroundColor: const Color(0xFFf5f5f5),
        btnOkOnPress: () {
          Navigator.of(context).pushNamedAndRemoveUntil("adminScreen", (Route<dynamic> route) => false);
          // Navigator.of(context).pushReplacementNamed("adminScreen");
        },
      ).show().then((_) {
        if (!mounted) return;
        Navigator.of(context).pushNamedAndRemoveUntil("adminScreen", (Route<dynamic> route) => false);

      });
    } catch (e) {
      if (!mounted) return;
      Navigator.of(context).pop();
      AwesomeDialog(
        context: context,
        dialogType: DialogType.error,
        title: 'Erreur',
        desc: 'Failed to add: ${e.toString()}',
        dialogBackgroundColor: const Color(0xFFf5f5f5),
      ).show();
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    descriptionController.dispose();
    orgranismeController.dispose();
    niveauController.dispose();
    dateController.dispose();
    URLController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    print(filieres);
    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),

      child: Scaffold(
        resizeToAvoidBottomInset: true,
        backgroundColor: const Color(0xFFf5f5f5),
        appBar: AppBar(backgroundColor: const Color(0xFFf5f5f5)),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.manual,
              physics: BouncingScrollPhysics(),
              child: Form(
                key: _key,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Nom de Certif", style: TextStyle(fontSize: 18)),
                    const SizedBox(height: 10),
                    CustomTextField(
                      hintText: "CCNA 200-301",
                      controller: nameController,
                      validator: (value) {
                        if (value?.trim().isEmpty ?? true) {
                          return "Veuillez remplir ce champ";
                        }
                      },
                    ),
                    const SizedBox(height: 10),
                    const Text("Description", style: TextStyle(fontSize: 18)),
                    const SizedBox(height: 10),
                    CustomTextField(
                      hintText:
                          "Une certification réseau reconnue mondialement couvrant les notions fondamentales.",
                      controller: descriptionController,
                      maxLines: 4,
                      validator: (value) {
                        if (value?.trim().isEmpty ?? true) {
                          return "Veuillez remplir ce champ";
                        }
                      },
                    ),
                    const SizedBox(height: 10),
                    const Text("Organisme ", style: TextStyle(fontSize: 18)),
                    const SizedBox(height: 10),
                    CustomTextField(
                      hintText: "Cisco",
                      controller: orgranismeController,
                      validator: (value) {
                        if (value?.trim().isEmpty ?? true) {
                          return "Veuillez remplir ce champ";
                        }
                      },
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      "Niveau de Certif",
                      style: TextStyle(fontSize: 18),
                    ),
                    const SizedBox(height: 10),
                    CustomTextField(
                      hintText: "Debutant",
                      controller: niveauController,
                      validator: (value) {
                        if (value?.trim().isEmpty ?? true) {
                          return "Veuillez remplir ce champ";
                        }
                      },
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      "Date d'examen(Optionnel)",
                      style: TextStyle(fontSize: 18),
                    ),
                    const SizedBox(height: 10),
                    CustomTextField(
                      hintText: "09/08/2025",
                      controller: dateController,
                    ),

                    const SizedBox(height: 10),
                    const Text(
                      "Lien d'inscription (Optionnel)",
                      style: TextStyle(fontSize: 18),
                    ),
                    const SizedBox(height: 10),
                    CustomTextField(
                      hintText: "www.cisco.com",
                      controller: URLController,
                    ),
                    const SizedBox(height: 10),
                    const Text("Public Cible", style: TextStyle(fontSize: 18)),
                    const SizedBox(height: 10),
                    ElevatedButton(
                      style: ButtonStyle(
                        backgroundColor: WidgetStateProperty.all(
                          const Color(0xFFE3F2FD),
                        ),
                        foregroundColor: WidgetStateProperty.all(
                          const Color(0xFF0D47A1),
                        ),
                      ),
                      onPressed: () async {
                        FocusManager.instance.primaryFocus?.unfocus();
                        await _showTransportationDialog(context);
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            filieres.isEmpty
                                ? "Choisir Filiere"
                                : filieres.join(' , '),
                          ),
                          const Icon(Icons.arrow_downward),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          if (_key.currentState!.validate()) {
                            if (filieres.isEmpty) {
                              AwesomeDialog(
                                context: context,
                                dialogType: DialogType.error,
                                title: 'Error',
                                desc: 'Choisir Public Cible !',
                                dialogBackgroundColor: const Color(0xFFf5f5f5),
                              ).show();
                            } else if (niveauController.text.isEmpty ||
                                dateController.text.isEmpty ||
                                URLController.text.isEmpty) {
                              _showAlertDialog(context);
                            } else {
                              addCertif();
                            }
                          }
                        },
                        style: ButtonStyle(
                          backgroundColor: WidgetStateProperty.all(
                            const Color(0xFF0D47A1),
                          ),
                          foregroundColor: WidgetStateProperty.all(
                            Colors.white,
                          ),
                          minimumSize: WidgetStateProperty.all(
                            const Size.fromHeight(48),
                          ),
                        ),
                        child: const Text("Ajouter Certif"),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  _showAlertDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFFf5f5f5),
          title: const Center(child: Text("Champs vides")),
          content: const Text(
            "Vous avez laissé des champs vides\n êtes-vous sûr de vouloir continuer ?",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
          ),
          actions: [
            TextButton(
              child: const Text(
                "Annuler",
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.w600,
                  fontSize: 18,
                ),
              ),
              onPressed: () {
                Navigator.pop(context);
              },
            ),
            TextButton(
              child: const Text(
                "publier",
                style: TextStyle(
                  color: Colors.blue,
                  fontWeight: FontWeight.w600,
                  fontSize: 18,
                ),
              ),
              onPressed: () {
                Navigator.pop(context);
                addCertif();
              },
            ),
          ],
        );
      },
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
                const Divider(height: 1),
                _buildOptionItem(context, 'Tous les filiéres', isSelectAll: true),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildOptionItem(BuildContext context, String text, {bool isSelectAll = false}) {
    bool isSelected = isSelectAll
        ? filieres.length == allMajors.length
        : filieres.contains(text);

    return Container(
      color: isSelected ? Colors.grey[200] : Colors.transparent,
      child: ListTile(
        title: Text(
          text,
          style: TextStyle(
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        trailing: isSelected
            ? const Icon(Icons.check, color: Colors.grey)
            : null,
        onTap: () {
          setState(() {
            if (isSelectAll) {
              if (filieres.length == allMajors.length) {
                filieres.clear();
              } else {
                filieres = List.from(allMajors);
              }
            } else {
              if (filieres.contains(text)) {
                filieres.remove(text);
              } else {
                filieres.add(text);
              }
            }
          });
          Navigator.pop(context, text);
        },
      ),
    );
  }}

// //To be used later
//
// FirebaseFirestore.instance
//     .collection('Certifications')
// .where('targetFilieres', arrayContains: 'GCR')
