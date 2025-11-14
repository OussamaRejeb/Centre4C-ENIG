import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:url_launcher/url_launcher.dart';


class AboutAppScreen extends StatelessWidget {
  const AboutAppScreen({super.key});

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
    return Scaffold(
      backgroundColor: Color(0xFFf5f5f5),
      appBar: AppBar(backgroundColor: Color(0xFFf5f5f5)),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(height: 5,),
            Container(
              padding: EdgeInsets.only(top: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(30),
                color: Colors.blue[100],
              ),
              child: Column(
                children: [
                  Icon(Icons.info, color: Colors.blue, size: 80),
                  Text(
                    "About App",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500, color: Color(0xFF212121)),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 10),
                    child: Text(
                      "MyCertif est une application dédiée à l’orientation, la certification et la valorisation des compétences des étudiants de l’ENIG.",
                      style: TextStyle(fontWeight: FontWeight.w400, fontSize: 16, color: Color(0xFF616161)),
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 20,),
            Container(
              padding: EdgeInsets.only(top: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(30),
                color: Colors.blue[100],

              ),
              child: Column(
                children: [
                  Image.asset("assets/images/coding.png", width: 50, height: 50,),
                  Text(
                    "About Developer",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500, color: Color(0xFF212121)),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        RichText(
                          text: TextSpan(
                            style: TextStyle(
                              fontWeight: FontWeight.w400,
                              fontSize: 16,
                              color: Color(0xFF616161),
                            ),
                            children: [
                              TextSpan(text: "L'application Centre4C a été développée par ", style: TextStyle(fontSize: 16)),
                              TextSpan(
                                text: "Oussama Ben Rejeb",
                                style: TextStyle(fontWeight: FontWeight.bold), // or FontWeight.w700
                              ),
                              TextSpan(text: ", étudiant en génie Communication & réseaux à l'ENIG.", style: TextStyle(fontSize: 16)),
                            ],
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            IconButton(onPressed: ()=>_launchURL("https://www.github.com/OussamaRejeb"), icon: SvgPicture.asset("assets/images/github.svg", width: 30, height: 30,),),
                            SizedBox(width: 20,),
                            IconButton(onPressed: ()=>_launchURL("https://www.linkedin.com/in/oussama-ben-rejeb-b64892208/"), icon: SvgPicture.asset("assets/images/linkedin.svg", width: 30, height: 30,)),
                          ],
                        )
                      ],
                    ),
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
