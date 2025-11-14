import 'package:certif/widgets/certification_widget.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class HomeScreen extends StatefulWidget {
  HomeScreen({super.key, required this.major, required this.userName});

  final String? major;
  final String? userName;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final colorMap = {
    "GCP": [Color(0xFFff9a9e), Color(0xFFfad0c4)],
    "GCR": [Color(0xFF424874), Color(0xFFDCD6F7)],
    "GEA": [Colors.blueGrey, Colors.grey],
    "GCV": [Colors.grey, Color(0xFFf8cba6)],
    "GM": [Color(0xFF666666), Color(0xFFDDDDDD)],
    //GM, GCV , GEA
  };

  final shadowMap = {
    "GCR": [
      // Subtle outer glow (matching the gradient)
      BoxShadow(
        color: Color(0xFF424874).withOpacity(0.6), // Dark base
        blurRadius: 15,
        spreadRadius: 1,
        offset: Offset(0, 4),
      ),
      BoxShadow(
        color: Color(0xFFDCD6F7).withOpacity(0.3), // Lavender accent
        blurRadius: 20,
        spreadRadius: -5,
        offset: Offset(0, 0),
      ),
      // Soft inner highlight for depth
      BoxShadow(
        color: Colors.white.withOpacity(0.1),
        blurRadius: 10,
        offset: Offset(-3, -3),
      ),
    ],
    "GCP": [
      BoxShadow(
        color: Colors.red.shade300.withOpacity(0.6),
        blurRadius: 12,
        offset: Offset(8, 8), // Stronger offset for depth
      ),
      // Brighter top-left highlight
      BoxShadow(
        color: Colors.white.withOpacity(0.8),
        blurRadius: 10,
        offset: Offset(-5, -5),
      ),
    ],
    "GEA": [
      BoxShadow(
        color: Color(0xFF2B193D).withOpacity(0.6), // Deep purple
        offset: Offset(6, 6),
        blurRadius: 12,
      ),
      BoxShadow(
        color: Color(0xFF7B9EA8).withOpacity(0.7), // Electric teal
        offset: Offset(-4, -4),
        blurRadius: 10,
      ),
    ],
    "GM": [
      // Deep shadow for mechanical depth
      BoxShadow(
        color: Color(0xFF2A2A2A).withOpacity(0.8), // Darker metallic shadow
        offset: Offset(5, 5),
        blurRadius: 8,
        spreadRadius: 1,
      ),
      // Medium shadow
      BoxShadow(
        color: Color(0xFF555555).withOpacity(0.6), // Medium metallic tone
        offset: Offset(-3, -3),
        blurRadius: 6,
        spreadRadius: 0.5,
      ),
      // Metallic highlight
      BoxShadow(
        color: Color(0xFFAAAAAA).withOpacity(0.9), // Bright metallic highlight
        offset: Offset(2, 2),
        blurRadius: 10,
        spreadRadius: 1,
      ),
    ],
    "GCV": [
      // Deep shadow for mechanical depth
      BoxShadow(
        color: Color(0xFF37474F).withOpacity(0.6), // Dark steel
        offset: Offset(6, 6),
        blurRadius: 12,
        spreadRadius: 1,
      ),
      // Metallic highlight
      BoxShadow(
        color: Color(0xFFCFD8DC).withOpacity(0.8), // Light steel
        offset: Offset(-4, -4),
        blurRadius: 10,
        spreadRadius: 0.5,
      ),
    ],
  };

  final major_name = {
    "GCP": "Génie\n Procedé\n   Chimique",
    "GCR": "Génie\n Communication\n  & Réseaux",
    "GEA": " Génie\n  Electrique\n    & Automatique",
    "GCV": " Génie\n   Civil",
    "GM": " Génie\n   Mécanique",
  };

  final major_available = {
    "GCR": TextStyle(
      color: Color(0xFF5B2C83),
      fontSize: 14,
      fontWeight: FontWeight.w700,
    ),
    "GCP": TextStyle(
      color: Colors.pink,
      fontSize: 14,
      fontWeight: FontWeight.w700,
    ),
    "GCV": TextStyle(
      color: Color(0xFFC06014),
      fontSize: 14,
      fontWeight: FontWeight.w700,
    ),
    "GM": TextStyle(
      color: Color(0xFF2B2B2B),
      fontSize: 14,
      fontWeight: FontWeight.w700,
    ),
    "GEA": TextStyle(
      color: Color(0xFF1F2A34),
      fontSize: 14,
      fontWeight: FontWeight.w700,
    ),
  };
  final box_available = {
    "GCR": BoxDecoration(
      borderRadius: BorderRadiusGeometry.circular(30),
      color: Color(0xFFEFE5FF),
    ),
    "GCP": BoxDecoration(
      borderRadius: BorderRadiusGeometry.circular(30),
      color: Colors.pink[50],
    ),
    "GCV": BoxDecoration(
      borderRadius: BorderRadiusGeometry.circular(30),
      color: Color(0xFFF6E7D8),
    ),
    "GM": BoxDecoration(
      borderRadius: BorderRadiusGeometry.circular(30),
      color: Color(0xFFE0E7EC),
    ),
    "GEA": BoxDecoration(
      borderRadius: BorderRadiusGeometry.circular(30),
      color: Color(0xFFD6DEE4),
    ),
  };

  List<QueryDocumentSnapshot> data = [];
  int numAvailable = 0;
  bool isloading = true;
  bool hasLoadedAll = false;

  getDataPerMajor() async {
    QuerySnapshot querySnapshot = await FirebaseFirestore.instance
        .collection('Certifications')
        .orderBy("createdAt", descending: true)
        .where('targetFilieres', arrayContains: widget.major)
        .limit(6)
        .get();
    setState(() {
      // data.addAll(querySnapshot.docs);
      data = querySnapshot.docs;
      numAvailable = data.length;
      isloading = false;
    });
  }

  loadMoreData() async {
    if (hasLoadedAll || isloading) return;

    setState(() {
      isloading = true;
    });

    // Get the last document from current data to start after it
    DocumentSnapshot lastDoc = data.last;

    QuerySnapshot querySnapshot = await FirebaseFirestore.instance
        .collection('Certifications')
        .orderBy("createdAt", descending: true)
        .where('targetFilieres', arrayContains: widget.major)
        .startAfterDocument(lastDoc)
        .get(); // Get all remaining documents

    setState(() {
      data.addAll(querySnapshot.docs);
      hasLoadedAll = true; // No more to load after this
      isloading = false;
      numAvailable = data.length;
    });
  }

  Future<void> _refresh() async {
    setState(() {
      //numAvailable = data.length;
      data.clear();
      isloading = true;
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
        backgroundColor: Color(0xFFf5f5f5),
        onRefresh: _refresh,
        displacement: 40.0,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SingleChildScrollView(
            physics: AlwaysScrollableScrollPhysics(), // Add this

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 20),
                Center(
                  child: Text(
                    "❝Your skills matter, share them.❝",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                      color: Colors.blueGrey[500],
                    ),
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  "Bonjour!\n ${widget.userName ?? "user"}",
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 23),
                ),
                SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      Container(
                        width: MediaQuery.of(context).size.width,
                        height: 180, // Slightly taller for better proportion
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors:
                                colorMap[widget.major] ??
                                [Colors.grey, Colors.grey.shade300],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(16),
                          // More rounded corners
                          boxShadow: shadowMap[widget.major],
                          border: Border.all(
                            color: Colors.white.withOpacity(0.4),
                            width: 1.5,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              major_name[widget.major] ?? "null",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            imageOnMajor(widget.major ?? "null"),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Certifications\nDisponibles",
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 20,
                      ),
                    ),
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: 110,
                          height: 60,
                          decoration: box_available[widget.major],
                        ),
                        Text(
                          " $numAvailable\nDisponibles",
                          style: major_available[widget.major],
                        ),
                      ],
                    ),
                  ],
                ),
                data.isEmpty && !isloading
                    ? SingleChildScrollView(
                        physics: AlwaysScrollableScrollPhysics(),
                        child: SizedBox(
                          height: MediaQuery.of(context).size.height * 0.5,
                          child: Center(child: Text('Please Refresh')),
                        ),
                      )
                    : Column(
                      children: [
                        ListView.separated(
                            shrinkWrap: true,
                            physics: NeverScrollableScrollPhysics(),
                            itemCount: data.length,
                            itemBuilder: (context, index) {
                              return CertificationWidget(
                                name: data[index]["name"],
                                provider: data[index]["provider"],
                                description: data[index]["description"],
                                niveau: data[index]["level"],
                                URL: data[index]["registrationLink"],
                                dateExam: data[index]["examDate"],
                                createdAt: data[index]["createdAt"],
                              );
                            },
                            separatorBuilder: (context, index) {
                              return SizedBox(height: 5);
                            },
                          ),
                      ],
                    ),
                if (data.length >= 6 && !hasLoadedAll)
                  TextButton(
                    onPressed: () {
                      loadMoreData();
                    },
                    child: isloading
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
        ),
      ),
    );
  }

  Widget imageOnMajor(String major) {
    switch (major) {
      case "GCP":
        return Transform.translate(
          offset: const Offset(-10, -30),
          child: SizedBox(
            width: 170,
            height: 170,
            child: SvgPicture.asset(
              "assets/images/chemistry.svg",
              fit: BoxFit.contain,
            ),
          ),
        );
      case "GCR":
        return Transform.translate(
          offset: Offset(-10, -50),
          child: SizedBox(
            width: 135,
            height: 150,
            child: Image.asset(
              "assets/images/gcr.png",
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) => Icon(Icons.error),
            ),
          ),
        );
      case "GEA":
        return Transform.translate(
          offset: const Offset(-15, -30),
          child: SizedBox(
            width: 130,
            height: 150,
            child: Image.asset(
              "assets/images/gea.png",
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) => Icon(Icons.error),
            ),
          ),
        );
      case "GCV":
        return Transform.translate(
          offset: const Offset(-10, -40),
          child: SizedBox(
            width: 180,
            height: 180,
            child: Image.asset(
              "assets/images/gcv.png",
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) => Icon(Icons.error),
            ),
          ),
        );
      case "GM":
        return Transform.translate(
          offset: const Offset(-10, -30),
          child: SizedBox(
            width: 160,
            height: 180,
            child: Image.asset(
              "assets/images/meca.png",
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) => Icon(Icons.error),
            ),
          ),
        );
      default:
        return const SizedBox.shrink();
    }
  }

  // imageOnMajor(String major) {
  //   return switch (major) {
  //     "GCP" => Transform.translate(
  //       offset: const Offset(-10, -30),
  //       child: SvgPicture.asset(
  //         "assets/images/chemistry.svg",
  //         width: 20,
  //         height: 170,
  //       ),
  //     ),
  //     "GCR" => Transform.translate(
  //       offset: Offset(-10, -50),
  //       child: Image.asset("assets/images/gcr.png", width: 135, height: 150,),
  //     ),
  //     "GEA" => Transform.translate(
  //       offset: const Offset(-15, -30),
  //       child: Image.asset("assets/images/gea.png", width: 130, height: 150),
  //     ),
  //     "GCV" => Transform.translate(
  //       offset: const Offset(-10, -40),
  //       child: Image.asset("assets/images/gcv.png", width: 180, height: 180),
  //     ),
  //     "GM" => Transform.translate(
  //       offset: const Offset(-10, -30),
  //       child: Image.asset("assets/images/gm.png", width: 165, height: 180),
  //     ),
  //     String() => null,
  //   };
  // }
}
