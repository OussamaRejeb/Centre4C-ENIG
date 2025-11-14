import 'package:certif/widgets/anouncment_widget.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AdminAnouncementsScreen extends StatefulWidget {
  const AdminAnouncementsScreen({super.key});

  @override
  State<AdminAnouncementsScreen> createState() => _AdminAnouncementsScreenState();
}

class _AdminAnouncementsScreenState extends State<AdminAnouncementsScreen> {

  bool isLoading = true;
  List<QueryDocumentSnapshot> data = [];

  getAnounces() async {
    QuerySnapshot querySnapshot = await FirebaseFirestore.instance
        .collection('Annonces')
        .orderBy("createdAt", descending: true)
        .get();
    setState(() {
      data.addAll(querySnapshot.docs);
      isLoading = false;
    });
  }
  Future<void> _refreshData() async {
    setState(() => isLoading = true);
    final snapshot = await FirebaseFirestore.instance
        .collection('Annonces')
        .orderBy("createdAt", descending: true)
        .get();
    setState(() {
      data = snapshot.docs; // Replace instead of addAll
      isLoading = false;
    });
  }
  @override
  void initState() {
    getAnounces();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFf5f5f5),
      body: isLoading ? Center(child: CircularProgressIndicator()) : Padding(
        padding: const EdgeInsets.all(14),
        child: ListView.builder(
          itemCount: data.length,
          itemBuilder: (context, index) {
            return AnouncmentWidget(
              isAdmin: true,
              id: data[index].id,
              title: data[index]["name"],
              message: data[index]["message"],
              date: data[index]["annonceDate"],
              URL: data[index]["registrationLink"],
              place: data[index]["place"],
              filieres: data[index]["targetFilieres"],
              createdAt: data[index]["createdAt"],
              onDelete: _refreshData,
            );
          },
        ),
      ),
    );
  }
}
