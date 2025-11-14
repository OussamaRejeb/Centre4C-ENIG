import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:url_launcher/url_launcher.dart';

class AnouncmentWidget extends StatefulWidget {
  const AnouncmentWidget({
    super.key,
    required this.title,
    required this.message,
    this.date,
    this.place,
    this.URL,
    required this.createdAt,
    this.isAdmin = false,
    this.id,
    this.onDelete,
    this.filieres= const [],

  });

  final String title;
  final String message;
  final String? date;
  final String? place;
  final String? URL;
  final Timestamp? createdAt;
  final bool isAdmin;
  final id;
  final VoidCallback? onDelete;
  final List<dynamic> filieres;



  @override
  State<AnouncmentWidget> createState() => _AnouncmentWidgetState();
}

class _AnouncmentWidgetState extends State<AnouncmentWidget> {
  String _formatTimestamp(Timestamp? timestamp) {
    if (timestamp == null) return 'Date non disponible';

    DateTime date = timestamp.toDate();
    return '${date.day}/${date.month}/${date.year}';
  }

  Future<void> _launchURL(String path) async {
    final Uri url = Uri.parse(
      path,
    );
    if (!await launchUrl(url)) {
      throw Exception('Could not launch $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 12,right: 12, top: 12), // Reduced vertical padding
      child: GestureDetector(
        onLongPress: (){
          if(widget.isAdmin){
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
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16), // Tighter padding
          child: Column(
            mainAxisSize: MainAxisSize.min, // Makes column hug its content
            children: [
              SvgPicture.asset("assets/images/announcement.svg", width: 50), // Slightly smaller icon
              SizedBox(height: 8),
              Column(
                children: [
                  Text(
                    widget.title,
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600), // Slightly smaller font
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 8),
                  Text(
                    widget.message,
                    style: TextStyle(fontSize: 14),
                    textAlign: TextAlign.center,
                  ),
                  if (widget.date != null || widget.place != null)
                    SizedBox(height: 8),
                  if (widget.date != null)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.date_range, size: 18),
                        SizedBox(width: 4),
                        Flexible(child: Text(widget.date!, style: TextStyle(color: Colors.grey[600]))),
                      ],
                    ),
                  if (widget.place != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.place, size: 18),
                              SizedBox(width: 4),
                              Flexible(child: Text(widget.place!)),
                            ],
                          ),
                    ),
                  if (widget.URL != null) ...[
                    SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () =>_launchURL(widget.URL!),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xFF0D47A1),
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(vertical: 12), // Better button proportions
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: Text("S'inscrire"),
                      ),
                    ),
                  ],
                  Text("Publié le: ${_formatTimestamp(widget.createdAt)}", style: TextStyle(color: Colors.grey),),
                  if(widget.isAdmin)
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: Color(0xFFB0BEC5)
                    ),
                    child: Text("${widget.filieres.join(', ')}"),
                  )
                ],
              ),
            ],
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
          title: const Center(child: Text("Supprimer Annonce")),
          content: const Text(
            "Cette action est irréversible. Confirmez-vous la suppression de cette annonce?",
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
                await FirebaseFirestore.instance.collection("Annonces").doc(widget.id).delete();
                Navigator.pop(context);
                if(widget.onDelete != null){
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