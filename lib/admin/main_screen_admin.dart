import 'package:certif/admin/admin_screen.dart';
import 'package:certif/admin/admin_anouncements_screen.dart';
import 'package:certif/admin/admin_certifications_screen.dart';
import 'package:certif/admin/statistics_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class MainScreenAdmin extends StatefulWidget {
  const MainScreenAdmin({super.key});

  @override
  State<MainScreenAdmin> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreenAdmin> {
  List<Widget> list_screen = [
    AdminScreen(),
    AdminCertificationsScreen(),
    AdminAnouncementsScreen(),
    StatisticsScreen(),
  ];
  int currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFf5f5f5),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Color(0xFFf5f5f5),
        currentIndex: currentIndex,
        onTap: (int? index) {
          setState(() {
            currentIndex = index ?? 0;
          });
        },
        items: [
          BottomNavigationBarItem(
            icon: SvgPicture.asset(
              "assets/images/add.svg",
              width: 27,
              colorFilter: ColorFilter.mode(
                currentIndex == 0 ? Colors.black : Colors.grey,
                BlendMode.srcIn,
              ),
            ),
            label: "Ajout",
          ),
          BottomNavigationBarItem(
            icon: SvgPicture.asset(
              "assets/images/certs.svg",
              width: 30,
              colorFilter: ColorFilter.mode(
                currentIndex == 1 ? Colors.black : Colors.grey,
                BlendMode.srcIn,
              ),
            ),
            label: "Certifications",
          ),
          BottomNavigationBarItem(
            icon: SvgPicture.asset(
              "assets/images/anounce.svg",
              width: 28,
              colorFilter: ColorFilter.mode(
                currentIndex == 2 ? Colors.black : Colors.grey,
                BlendMode.srcIn,
              ),
            ),
            label: "annonces",
          ),
          BottomNavigationBarItem(
            icon: SvgPicture.asset(
              "assets/images/stats.svg",
              width: 30,
              colorFilter: ColorFilter.mode(
                currentIndex == 3 ? Colors.black : Colors.grey,
                BlendMode.srcIn,
              ),
            ),
            label: "Statistique",
          ),
        ],
      ),
      body: SafeArea(child: list_screen[currentIndex]),
    );
  }
}
