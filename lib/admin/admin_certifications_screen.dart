import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../widgets/certification_widget.dart';

class AdminCertificationsScreen extends StatefulWidget {
  const AdminCertificationsScreen({super.key});

  @override
  State<AdminCertificationsScreen> createState() => _AdminCertificationsScreenState();
}

class _AdminCertificationsScreenState extends State<AdminCertificationsScreen> {
  bool isLoading = true;
  List<QueryDocumentSnapshot> data = [];

  getCerts() async {
    QuerySnapshot querySnapshot = await FirebaseFirestore.instance
        .collection('Certifications')
        .orderBy("createdAt", descending: true).get();
    setState(() {
      data.addAll(querySnapshot.docs);
      isLoading = false;
    });
  }
  Future<void> _refreshData() async {
    setState(() => isLoading = true);
    final snapshot = await FirebaseFirestore.instance
        .collection('Certifications')
        .orderBy("createdAt", descending: true)
        .get();
    setState(() {
      data = snapshot.docs; // Replace instead of addAll
      isLoading = false;
    });
  }
  @override
  void initState() {
    getCerts();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFf5f5f5),
      body: isLoading ? Center(child: CircularProgressIndicator()): Padding(
        padding: const EdgeInsets.all(12),
        child: SingleChildScrollView(
          child: ListView.builder(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            itemCount: data.length,
            itemBuilder: (context, index) {
              return CertificationWidget(
                id : data[index].id,
                isAdmin: true,
                name: data[index]["name"],
                provider: data[index]["provider"],
                description: data[index]["description"],
                niveau: data[index]["level"],
                URL: data[index]["registrationLink"],
                dateExam: data[index]["examDate"],
                filieres: data[index]["targetFilieres"],
                createdAt: data[index]["createdAt"],
                onDelete: _refreshData,  // Pass the refresh callback

              );
            },
          ),
        ),
      ),
    );
  }
}
