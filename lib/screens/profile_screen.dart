import 'package:certif/screens/about_app_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:url_launcher/url_launcher.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  // Future<void> _launchURL() async {
  //   final Uri url = Uri.parse(
  //     "https://enig.rnu.tn/fra/pages/979/Centre-4C-ENIG",
  //   );
  //   if (!await launchUrl(url)) {
  //     throw Exception('Could not launch $url');
  //   }
  // }
  Future<void> _launchURL() async {
    final Uri url = Uri.parse(
      "https://docs.google.com/forms/d/e/1FAIpQLSdecuvwwQoG9sDCERfylMv1azV9kF-HQmUbirBrUo-GuRjY4w/viewform?usp=dialog",
    );
    if (!await launchUrl(url)) {
      throw Exception('Could not launch $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFf5f5f5),
      body: Padding(
        padding: const EdgeInsets.all(8),
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              SizedBox(height: 20),
              // Stack(
              //   alignment: Alignment.center,
              //   children: [
              //     Container(
              //       padding: EdgeInsets.only(top: 5),
              //       width: MediaQuery.of(context).size.width,
              //       height: 370,
              //       decoration: BoxDecoration(
              //         color: Colors.white,
              //         borderRadius: BorderRadius.circular(40),
              //       ),
              //       child: Transform.translate(
              //         offset: Offset(0, -140),
              //         child: Stack(
              //           alignment: Alignment.center,
              //           children: [
              //             Container(
              //               decoration: BoxDecoration(
              //                 borderRadius: BorderRadiusGeometry.circular(30),
              //                 color: Colors.blue[100],
              //               ),
              //               width: 80,
              //               height: 80,
              //             ),
              //
              //             Image.asset(
              //               'assets/images/authorized.png',
              //               height: 50,
              //               width: 50,
              //             ),
              //           ],
              //         ),
              //       ),
              //     ),
              //     Padding(
              //       padding: const EdgeInsets.all(30),
              //       child: Column(
              //         crossAxisAlignment: CrossAxisAlignment.center,
              //         mainAxisAlignment: MainAxisAlignment.center,
              //         children: [
              //           SizedBox(height: 60),
              //
              //           Text(
              //             "Authorized Certification\n               Center",
              //             style: TextStyle(
              //               fontWeight: FontWeight.w600,
              //               fontSize: 22,
              //             ),
              //           ),
              //           SizedBox(height: 10),
              //           Text(
              //             "Centre4C est un centre officiellement certifié et accrédité, rattaché à l'École Nationale d'Ingénieurs de Gabès (ENIG).",
              //             style: TextStyle(
              //               fontSize: 16,
              //               color: Color(0xFF757575),
              //             ),
              //           ),
              //           SizedBox(height: 20),
              //           Row(
              //             mainAxisAlignment: MainAxisAlignment.start,
              //             children: [
              //               Column(
              //                 children: [
              //                   SvgPicture.asset(
              //                     "assets/images/partenariat.svg",
              //                     colorFilter: ColorFilter.mode(
              //                       Color(0xFF374151),
              //                       BlendMode.srcIn,
              //                     ),
              //                     width: 30,
              //                     height: 30,
              //                   ),
              //                   Text(
              //                     "Partenariats\nInternationaux",
              //                     style: TextStyle(
              //                       fontWeight: FontWeight.w600,
              //                       color: Color(0xFF374151),
              //                     ),
              //                   ),
              //                 ],
              //               ),
              //               SizedBox(width: 11),
              //               Column(
              //                 children: [
              //                   SvgPicture.asset(
              //                     "assets/images/monitor.svg",
              //                     width: 30,
              //                     height: 30,
              //                     colorFilter: ColorFilter.mode(
              //                       Color(0xFF374151),
              //                       BlendMode.srcIn,
              //                     ),
              //                   ),
              //                   Text(
              //                     "Reconnu\npar l'Etat",
              //                     style: TextStyle(
              //                       fontWeight: FontWeight.w600,
              //                       color: Color(0xFF374151),
              //                     ),
              //                   ),
              //                 ],
              //               ),
              //               SizedBox(width: 16),
              //               Column(
              //                 children: [
              //                   SvgPicture.asset(
              //                     "assets/images/graduation.svg",
              //                     width: 30,
              //                     height: 30,
              //                     colorFilter: ColorFilter.mode(
              //                       Color(0xFF374151),
              //                       BlendMode.srcIn,
              //                     ),
              //                   ),
              //                   Text(
              //                     "Compétences\nNumérique",
              //                     style: TextStyle(
              //                       fontWeight: FontWeight.w600,
              //                       color: Color(0xFF374151),
              //                     ),
              //                   ),
              //                 ],
              //               ),
              //             ],
              //           ),
              //         ],
              //       ),
              //     ),
              //   ],
              // ),
              Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    padding: EdgeInsets.only(top: 5),
                    width: MediaQuery.of(context).size.width,
                    height: 370,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(40),
                    ),
                    child: Transform.translate(
                      offset: Offset(0, -140),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadiusGeometry.circular(30),
                              color: Colors.blue[100],
                            ),
                            width: 80,
                            height: 80,
                          ),

                          Image.asset(
                            'assets/images/authorized.png',
                            height: 50,
                            width: 50,
                          ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(25),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(height: 60),

                        Text(
                          "Learning & Certification\n               Space",
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 22,
                          ),
                        ),
                        SizedBox(height: 10),
                        Text(
                          "Une application dédiée à la diffusion d’informations sur les certifications & opportunités pour les étudiants.",
                          style: TextStyle(
                            fontSize: 16,
                            color: Color(0xFF757575),
                          ),
                        ),
                        SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Column(
                              children: [
                                SvgPicture.asset(
                                  "assets/images/partenariat.svg",
                                  colorFilter: ColorFilter.mode(
                                    Color(0xFF374151),
                                    BlendMode.srcIn,
                                  ),
                                  width: 30,
                                  height: 30,
                                ),
                                Text(
                                  "Informations\ncentralisées",
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF374151),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(width: 11),
                            Column(
                              children: [
                                SvgPicture.asset(
                                  "assets/images/monitor.svg",
                                  width: 30,
                                  height: 30,
                                  colorFilter: ColorFilter.mode(
                                    Color(0xFF374151),
                                    BlendMode.srcIn,
                                  ),
                                ),
                                Text(
                                  "Accès\nsimple",
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF374151),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(width: 16),
                            Column(
                              children: [
                                SvgPicture.asset(
                                  "assets/images/graduation.svg",
                                  width: 30,
                                  height: 30,
                                  colorFilter: ColorFilter.mode(
                                    Color(0xFF374151),
                                    BlendMode.srcIn,
                                  ),
                                ),
                                Text(
                                  "Compétences\nNumérique",
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF374151),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 10),
              ElevatedButton(
                onPressed: () {
                  _launchURL();
                },
                style: ButtonStyle(
                  backgroundColor: WidgetStateProperty.all(Color(0xFF0D47A1)),
                  foregroundColor: WidgetStateProperty.all(Colors.white),
                  fixedSize: WidgetStateProperty.all(
                    Size(MediaQuery.of(context).size.width, 15),
                  ),
                ),
                child: Text("Rate This App"),
              ),
              SizedBox(height: 20),
              Text(
                'Mon Compte',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 22),
              ),
              SizedBox(height: 20),
              // ListTile(
              //   onTap: () {},
              //   title: Text("User details", style: TextStyle(fontSize: 18)),
              //   leading: Icon(Icons.person_outline_rounded),
              //   trailing: Icon(Icons.arrow_forward),
              // ),
              // Divider(thickness: 1),
              ListTile(
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (BuildContext context) {
                    return AboutAppScreen();
                  }));
                },
                title: Text("À propos de l’application",style: TextStyle(fontSize: 18)),
                leading: Icon(Icons.info_outline),
                trailing: Icon(Icons.arrow_forward),
              ),
              Divider(thickness: 1),
              ListTile(
                onTap: () async {
                  try {
                    await FirebaseAuth.instance.signOut();
                    // Let MainScreen handle the navigation automatically
                    // The auth state change will trigger the redirect
                  } catch (e) {
                    print('Logout error: $e');
                  }
                },
                title: Text("Déconnexion", style: TextStyle(fontSize: 18)),
                leading: Icon(Icons.exit_to_app),
                trailing: Icon(Icons.arrow_forward),
              ),
          
            ],
          ),
        ),
      ),
    );
  }
}
