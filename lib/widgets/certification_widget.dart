import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:url_launcher/url_launcher.dart';

class CertificationWidget extends StatefulWidget {
  const CertificationWidget({
    super.key,
    required this.name,
    required this.provider,
    required this.description,
    required this.niveau,
    this.URL,
    this.dateExam,
    required this.createdAt,
    this.isAdmin = false,
    this.id,
    this.filieres = const [],
    this.onDelete,
  });

  final String name;
  final String provider;
  final String description;
  final String niveau;
  final String? URL;
  final String? dateExam;
  final Timestamp? createdAt;
  final bool isAdmin;
  final List<dynamic> filieres;
  final id;
  final VoidCallback? onDelete;

  @override
  State<CertificationWidget> createState() => _CertificationWidgetState();
}

class _CertificationWidgetState extends State<CertificationWidget> {
  String _formatTimestamp(Timestamp? timestamp) {
    if (timestamp == null) return 'Date non disponible';

    DateTime date = timestamp.toDate();
    return '${date.day}/${date.month}/${date.year}';
  }

  Future<void> _launchURL(String path) async {
    final Uri url = Uri.parse(path);
    if (!await launchUrl(url)) {
      throw Exception('Could not launch $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      child: GestureDetector(
        onLongPress: () async {
          if (widget.isAdmin) {
            _showAlertDialog(context);
          }
        },
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.2),
                spreadRadius: 2,
                blurRadius: 5,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.only(
              top: 16,
              left: 16,
              right: 16,
              bottom: 10,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    organizationImage(),
                    SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.name,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 20,
                            ),
                          ),
                          Text(
                            "Offered by ${widget.provider}",
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10),
                Text(
                  widget.description,
                  style: TextStyle(fontWeight: FontWeight.w400, fontSize: 16),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.date_range,
                              color: Colors.grey[600],
                              size: 20,
                            ),
                            SizedBox(width: 5),
                            widget.dateExam == null
                                ? Text(
                                    "non spécifié",
                                    style: TextStyle(color: Colors.grey[600]),
                                  )
                                : ConstrainedBox(
                                    constraints: BoxConstraints(maxWidth: 150),
                                    child: Text(
                                      "${widget.dateExam}",
                                      style: TextStyle(color: Colors.grey[600]),
                                    ),
                                  ),
                          ],
                        ),
                        SizedBox(height: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                ConstrainedBox(
                                  constraints: BoxConstraints(maxWidth: 150),
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(10),
                                      color: Colors.purple[100],
                                    ),
                                    child: Text(widget.niveau),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 10),
                            (widget.URL != null && widget.createdAt == null) ? ConstrainedBox(
                              constraints: BoxConstraints(maxWidth: 140),
                              child: Text(
                                "Publié le: ${_formatTimestamp(widget.createdAt)}",
                                style: TextStyle(color: Colors.grey),
                              ),
                            ) :
                            Text(
                              "Publié le: ${_formatTimestamp(widget.createdAt)}",
                              style: TextStyle(color: Colors.grey),
                            ),
                            SizedBox(height: 10),
                            if (widget.isAdmin)
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  color: Colors.grey[350],
                                ),
                                child: Text("${widget.filieres.join(', ')}"),
                              ),
                          ],
                        ),
                      ],
                    ),
                    if (widget.URL != null)
                      Transform.translate(
                        offset: Offset(0, -10),
                        child: ElevatedButton(
                          onPressed: () => _launchURL(widget.URL!),
                          child: Text("S'inscrire"),
                          style: ElevatedButton.styleFrom(
                            padding: EdgeInsets.symmetric(horizontal: 16),
                            backgroundColor: Color(0xFF1976D2),
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  organizationImage() {
    switch (widget.provider.trim().toLowerCase()) {
      case "cisco":
        return SvgPicture.asset(
          "assets/images/cisco.svg",
          width: 50,
          height: 50,
          fit: BoxFit.contain,
        );
      case "microsoft":
        return SvgPicture.asset(
          "assets/organizations/Microsoft.svg",
          width: 50,
          height: 50,
          fit: BoxFit.contain,
        );
      case "aws":
        return SvgPicture.asset(
          "assets/organizations/aws1.svg",
          width: 30,
          height: 35,
          fit: BoxFit.contain,
        );
      case "comptia":
        return Image.asset(
          "assets/organizations/Comptia.png",
          width: 50,
          height: 50,
          fit: BoxFit.contain,
        );
      case "nividia":
        return SvgPicture.asset(
          "assets/organizations/Nvidia.svg",
          width: 50,
          height: 40,
          fit: BoxFit.contain,
        );
      case "huawei":
        return SvgPicture.asset(
          "assets/organizations/Huawei.svg",
          width: 50,
          height: 50,
          fit: BoxFit.contain,
        );
      case "oracle":
        return Transform.translate(
          offset: Offset(0, 12),
          child: SvgPicture.asset(
            "assets/organizations/Oracle.svg",
            width: 5,
            height: 10,
            fit: BoxFit.contain,
          ),
        );
      case "solidworks":
        return SvgPicture.asset(
          "assets/organizations/SolidWorks.svg",
          width: 50,
          height: 50,
          fit: BoxFit.contain,
        );
      case "aspen":
        return Transform.translate(
          offset: Offset(0, 10),
          child: SvgPicture.asset(
            "assets/organizations/Aspen.svg",
            height: 20,
            fit: BoxFit.contain,
          ),
        );
      case "ndg":
        return Transform.translate(
          offset: Offset(0, 8),
          child: SvgPicture.asset(
            "assets/organizations/ndg.svg",
            width: 20,
            height: 15,
            fit: BoxFit.contain,
          ),
        );
      case "nokia":
        return Transform.translate(
          offset: Offset(0, 12),
          child: SvgPicture.asset(
            "assets/organizations/nokia.svg",
            width: 15,
            height: 12,
            fit: BoxFit.contain,
          ),
        );
      default:
        return Image.asset("assets/images/default.png", width: 50, height: 50);
    }
  }

  _showAlertDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFFf5f5f5),
          title: const Center(child: Text("Supprimer Certification")),
          content: const Text(
            "Cette action est irréversible. Confirmez-vous la suppression de cette certification?",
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
                "Supprimer",
                style: TextStyle(
                  color: Colors.blue,
                  fontWeight: FontWeight.w600,
                  fontSize: 18,
                ),
              ),
              onPressed: () async {
                await FirebaseFirestore.instance
                    .collection("Certifications")
                    .doc(widget.id)
                    .delete();
                Navigator.pop(context);
                if (widget.onDelete != null) {
                  widget.onDelete!();
                }
              },
            ),
          ],
        );
      },
    );
  }
}
