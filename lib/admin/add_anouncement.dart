import 'dart:async';

import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../models/anonce_model.dart';
import '../models/notification_model.dart';
import '../services/notification_helper.dart';
import '../widgets/custom_text_field.dart';

class AddAnouncement extends StatefulWidget {
  const AddAnouncement({super.key});

  @override
  State<AddAnouncement> createState() => _AddAnouncementState();
}

class _AddAnouncementState extends State<AddAnouncement> {
  final GlobalKey<FormState> _formKey = GlobalKey();
  final TextEditingController _titreController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _placeController = TextEditingController();
  final TextEditingController _urlController = TextEditingController();
  final FocusNode _titreFocusNode = FocusNode();
  final FocusNode _messageFocusNode = FocusNode();
  List<String> _filieres = [];
  final List<String> allMajors = ['GCR', 'GCP', 'GEA', 'GM', 'GCV'];

  final _debouncer = _Debouncer(milliseconds: 300);

  final CollectionReference _annonces = FirebaseFirestore.instance.collection(
    'Annonces',
  );

  @override
  void dispose() {
    _titreController.dispose();
    _messageController.dispose();
    _dateController.dispose();
    _urlController.dispose();
    _titreFocusNode.dispose();
    _messageFocusNode.dispose();
    super.dispose();
  }
  addNotif(String title)async {
    final notif = NotifModel(
      createdAt: Timestamp.now(),
      notif: "Une Nouvelle Annonce",
      title: title,
      isRead: false,
      targetFilieres: _filieres,
    );
    await FirebaseFirestore.instance
        .collection('Notifications')
        .add(notif.toMap());
  }
  Future<void> _addAnnonce() async {
    FocusManager.instance.primaryFocus?.unfocus();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final annonce = AnonceModel(
        id: '',
        titre: _titreController.text,
        message: _messageController.text,
        annonceDate: _dateController.text.isEmpty ? null : _dateController.text,
        registrationLink: _urlController.text.isEmpty
            ? null
            : _urlController.text,
        lieu: _placeController.text.isEmpty ? null : _placeController.text,
        targetFilieres: _filieres,
        createdAt: Timestamp.now(),
      );

      await _annonces.add(annonce.toMap());
      addNotif(_titreController.text);
      for (String filiere in _filieres) {
        try {
          await NotificationService.sendToTopic(
            filiere,
            title: "Nouvelle Annonce",
            body: "${_titreController.text}",
            route: '/mainScreen',

          );
        } catch (e) {
          debugPrint('Error sending notification to $filiere: $e');
        }
      }
      if (!mounted) return;
      Navigator.of(context).pop();

      await AwesomeDialog(
        context: context,
        dialogType: DialogType.success,
        title: 'Succès',
        desc: 'Votre Annonce est ajoutée!',
        dialogBackgroundColor: const Color(0xFFf5f5f5),
        btnOkOnPress: () {
          Navigator.of(context).pushNamedAndRemoveUntil("adminScreen", (Route<dynamic> route) => false);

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
        title: 'Error',
        desc: 'Failed to add announcement: ${e.toString()}',
        dialogBackgroundColor: const Color(0xFFf5f5f5),
      ).show();
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        backgroundColor: const Color(0xFFf5f5f5),
        appBar: AppBar(backgroundColor: const Color(0xFFf5f5f5), elevation: 0),
        body: SafeArea(
          child: SingleChildScrollView(
            physics: BouncingScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Titre", style: TextStyle(fontSize: 18)),
                    const SizedBox(height: 10),
                    CustomTextField(
                      maxLines: 2,
                      hintText: "Inscription ouverte aux ateliers...",
                      controller: _titreController,
                      focusNode: _titreFocusNode,
                      textInputAction: TextInputAction.next,
                      validator: (value) {
                        if (value?.trim().isEmpty ?? true) {
                          return "Ce champ est obligatoire";
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 10),
                    const Text("Message", style: TextStyle(fontSize: 18)),
                    const SizedBox(height: 10),
                    CustomTextField(
                      hintText: "Participez à nos ateliers gratuits...",
                      controller: _messageController,
                      focusNode: _messageFocusNode,
                      maxLines: 4,
                      textInputAction: TextInputAction.next,
                      validator: (value) {
                        if (value?.trim().isEmpty ?? true) {
                          return "Ce champ est obligatoire";
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      "Date d'examen (Optionnel)",
                      style: TextStyle(fontSize: 18),
                    ),
                    const SizedBox(height: 10),
                    CustomTextField(
                      hintText: "09/08/2025",
                      controller: _dateController,
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 10),
                    const SizedBox(height: 10),
                    const Text(
                      "Lieu (Optionnel)",
                      style: TextStyle(fontSize: 18),
                    ),
                    const SizedBox(height: 10),
                    CustomTextField(
                      hintText: "Salle de conférence",
                      controller: _placeController,
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      "Lien d'inscription (Optionnel)",
                      style: TextStyle(fontSize: 18),
                    ),
                    const SizedBox(height: 10),
                    CustomTextField(
                      hintText: "www.4C.com",
                      controller: _urlController,
                      textInputAction: TextInputAction.done,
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
                            _filieres.isEmpty
                                ? "Choisir Filière"
                                : _filieres.join(', '),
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
                          if (_formKey.currentState!.validate()) {
                            FocusManager.instance.primaryFocus?.unfocus();

                            if (_filieres.isEmpty) {
                              AwesomeDialog(
                                context: context,
                                dialogType: DialogType.error,
                                title: 'Erreur',
                                desc: 'Veuillez choisir un public cible!',
                                dialogBackgroundColor: const Color(0xFFf5f5f5),
                              ).show();
                            } else if (_dateController.text.isEmpty || _placeController.text.isEmpty ||_urlController.text.isEmpty){
                              _showAlertDialog(context);
                            }else{
                              _addAnnonce();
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
                        child: const Text("Ajouter Annonce"),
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
                _addAnnonce();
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
        ? _filieres.length == allMajors.length
        : _filieres.contains(text);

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
              if (_filieres.length == allMajors.length) {
                _filieres.clear();
              } else {
                _filieres = List.from(allMajors);
              }
            } else {
              if (_filieres.contains(text)) {
                _filieres.remove(text);
              } else {
                _filieres.add(text);
              }
            }
          });
          Navigator.pop(context, text);
        },
      ),
    );
  }}


class _Debouncer {
  final int milliseconds;
  Timer? _timer;

  _Debouncer({required this.milliseconds});

  void run(VoidCallback action) {
    _timer?.cancel();
    _timer = Timer(Duration(milliseconds: milliseconds), action);
  }
}