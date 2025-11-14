import 'package:certif/widgets/users_widget.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:certif/models/user_model.dart';

class UsersScreen extends StatefulWidget {
  const UsersScreen({super.key});

  @override
  State<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen> {
  List<UserModel> users = [];
  bool isloading = true;

  getUsers() async {
    QuerySnapshot querySnapshot = await FirebaseFirestore.instance
        .collection("users").orderBy("createdAt", descending: true)
        .get();

    setState(() {
      users = querySnapshot.docs.map((doc) => UserModel.fromFirestore(doc)).toList();
      isloading = false;
    });
  }

  @override
  void initState() {
    getUsers();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFf5f5f5),
      appBar: AppBar(backgroundColor: const Color(0xFFf5f5f5)),
      body: users.isEmpty && isloading
          ? Center(child: CircularProgressIndicator())
          : ListView.builder(
        itemCount: users.length,
        itemBuilder: (context, index) {
          final user = users[index];
          return UsersWidget(
            userName: user.name,
            email: user.email,
            cin: user.id,
            major: user.major,
            createdAt: user.createdAt,
          );
        },
      ),
    );
  }
}