import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class PercentagePieChart extends StatelessWidget {
  const PercentagePieChart({
    super.key,
    required this.percentGcr,
    required this.percentGcp,
    required this.percentGea,
    required this.percentGm,
    required this.percentGcv,
    required this.countGcr,
    required this.countGcp,
    required this.countGea,
    required this.countGm,
    required this.countGcv,
  });

  final double percentGcr;
  final double percentGcp;
  final double percentGea;
  final double percentGm;
  final double percentGcv;
  final int countGcr;
  final int countGcp;
  final int countGea;
  final int countGm;
  final int countGcv;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: 300,
          child: PieChart(
            PieChartData(
              sections: _createSections(),
              sectionsSpace: 0,
              centerSpaceRadius: 35,
              startDegreeOffset: -90,
            ),
          ),
        ),
        const SizedBox(height: 40),
        _buildLegend(),
      ],
    );
  }

  Widget _buildLegend() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 20,
        runSpacing: 10,
        children: [
          _legendItem(Colors.blue, 'GCR', percentGcr, countGcr),
          _legendItem(Colors.green, 'GCP', percentGcp, countGcp),
          _legendItem(Colors.orange, 'GEA', percentGea, countGea),
          _legendItem(Colors.red, 'GM', percentGm, countGm),
          _legendItem(Colors.purple, 'GCV', percentGcv, countGcv),
        ],
      ),
    );
  }

  Widget _legendItem(Color color, String text, double percent, int count) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '$text: $count (${percent.toStringAsFixed(1)}%)',
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  List<PieChartSectionData> _createSections() {
    return [
      PieChartSectionData(
        color: Colors.blue,
        value: percentGcr,
        title: '${percentGcr.toStringAsFixed(1)}%',
        radius: 130,
        titleStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      PieChartSectionData(
        color: Colors.green,
        value: percentGcp,
        title: '${percentGcp.toStringAsFixed(1)}%',
        radius: 130,
        titleStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      PieChartSectionData(
        color: Colors.orange,
        value: percentGea,
        title: '${percentGea.toStringAsFixed(1)}%',
        radius: 130,
        titleStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      PieChartSectionData(
        color: Colors.red,
        value: percentGm,
        title: '${percentGm.toStringAsFixed(1)}%',
        radius: 130,
        titleStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      PieChartSectionData(
        color: Colors.purple,
        value: percentGcv,
        title: '${percentGcv.toStringAsFixed(1)}%',
        radius: 130,
        titleStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    ];
  }
}