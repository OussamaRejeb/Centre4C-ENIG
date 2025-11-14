import 'package:certif/admin/users_screen.dart';
import 'package:certif/widgets/pie_chart_widget.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  Future<Map<String, int>> _fetchCounts() async {
    final users = FirebaseFirestore.instance.collection('users').where('role', isEqualTo:"user");
    final majors = ['GCR', 'GCP', 'GEA', 'GM', 'GCV'];

    // Count per major (no doc downloads)
    final majorCountFutures = majors
        .map((m) => users.where('major', isEqualTo: m).count().get())
        .toList();

    // Total across all users
    final totalFuture = users.count().get();

    // Wait for everything in parallel
    final results = await Future.wait([...majorCountFutures, totalFuture]);

    // Build the map with per-major counts + TOTAL
    final counts = <String, int>{
      for (var i = 0; i < majors.length; i++) majors[i]: (results[i]).count!,
      'TOTAL': (results.last).count!,
    };

    return counts;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFf5f5f5),
      body: Center(
        child: FutureBuilder<Map<String, int>>(
          future: _fetchCounts(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const CircularProgressIndicator();
            }
            if (snapshot.hasError) {
              return Text('Error: ${snapshot.error}');
            }

            final counts = snapshot.data!;
            final total = counts['TOTAL'] ?? 0;

            // Helper for real percentages (0–100)
            double pct(String key) {
              final c = counts[key] ?? 0;
              return total == 0 ? 0 : (c / total) * 100.0;
            }

            return SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (BuildContext context) {
                            return UsersScreen();
                          },
                        ),
                      );
                    },
                    child: Text("Voir tous les étudiants"),
                    style: ButtonStyle(
                      backgroundColor: WidgetStateProperty.all(Colors.brown),
                      foregroundColor: WidgetStateProperty.all(Colors.white)
                    )
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Nombre total des Etudiants: $total',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 30),
                  PercentagePieChart(
                    percentGcr: pct('GCR'),
                    percentGcp: pct('GCP'),
                    percentGea: pct('GEA'),
                    percentGm: pct('GM'),
                    percentGcv: pct('GCV'),
                    countGcr: counts['GCR'] ?? 0,
                    countGcp: counts['GCP'] ?? 0,
                    countGea: counts['GEA'] ?? 0,
                    countGm: counts['GM'] ?? 0,
                    countGcv: counts['GCV'] ?? 0,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
