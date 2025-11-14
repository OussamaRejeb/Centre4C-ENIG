import 'package:certif/widgets/anouncment_widget.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AnouncmentsScreen extends StatefulWidget {
  const AnouncmentsScreen({super.key, required this.major});

  final String? major;

  @override
  State<AnouncmentsScreen> createState() => _AnouncmentsScreenState();
}

class _AnouncmentsScreenState extends State<AnouncmentsScreen> {
  List<QueryDocumentSnapshot> data = [];
  bool isLoading = true;
  bool hasLoadedAll = false;

  getDataPerMajor() async {
    QuerySnapshot querySnapshot = await FirebaseFirestore.instance
        .collection('Annonces')
        .orderBy("createdAt", descending: true)
        .where('targetFilieres', arrayContains: widget.major)
        .limit(6)
        .get();
    setState(() {
      data =
          querySnapshot.docs; // Replace instead of addAll to avoid duplicates
      isLoading = false;
    });
  }

  loadMoreData() async {
    if (hasLoadedAll || isLoading) return;

    setState(() {
      isLoading = true;
    });

    // Get the last document from current data to start after it
    DocumentSnapshot lastDoc = data.last;

    QuerySnapshot querySnapshot = await FirebaseFirestore.instance
        .collection('Annonces')
        .orderBy("createdAt", descending: true)
        .where('targetFilieres', arrayContains: widget.major)
        .startAfterDocument(lastDoc)
        .get(); // Get all remaining documents

    setState(() {
      data.addAll(querySnapshot.docs);
      hasLoadedAll = true; // No more to load after this
      isLoading = false;
    });
  }

  Future<void> _refresh() async {
    setState(() {
      data.clear();
      isLoading = true;
      hasLoadedAll = false;
    });

    await getDataPerMajor();
  }

  @override
  void initState() {
    getDataPerMajor();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFf5f5f5),
      body: RefreshIndicator(
        color: Colors.black,
        displacement: 60.0,
        backgroundColor: Color(0xFFf5f5f5),
        onRefresh: _refresh,
        child: data.isEmpty && !isLoading
            ? SingleChildScrollView(
                physics: AlwaysScrollableScrollPhysics(),
                child: SizedBox(
                  height: MediaQuery.of(context).size.height,
                  child: Center(child: Text('Please Refresh')),
                ),
              )
            : Column(
              children: [
                Expanded(
                  child: ListView.separated(
                      physics: AlwaysScrollableScrollPhysics(),
                      itemCount: data.length,
                      itemBuilder: (context, index) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 2,
                          ),
                          child: AnouncmentWidget(
                            title: data[index]["name"],
                            message: data[index]["message"],
                            date: data[index]["annonceDate"],
                            URL: data[index]["registrationLink"],
                            place: data[index]["place"],
                            createdAt: data[index]["createdAt"],
                          ),
                        );
                      },
                      separatorBuilder: (context, index) {
                        return SizedBox(height: 1);
                      },
                    ),
                ),
                if (data.length >= 6 && !hasLoadedAll)
                  TextButton(
                    onPressed: () {
                      loadMoreData();
                    },
                    child: isLoading
                        ? Center(child: CircularProgressIndicator())
                        : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Voir Plus  ",
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                        Icon(
                          Icons.arrow_downward,
                          color: Colors.grey[600],
                        ),
                      ],
                    ),
                  ),
              ],
            ),
      ),
    );
  }
}
