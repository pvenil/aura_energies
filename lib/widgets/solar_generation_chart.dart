import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class SolarGenerationChart extends StatelessWidget {
  final String type;
  final double solar;
  final double load;
  final double export;
  final double import;

  const SolarGenerationChart({
    super.key,
    required this.type,
    required this.solar,
    required this.load,
    required this.export,
    required this.import,
  });

  @override
  Widget build(BuildContext context) {
    final List<ChartData> chartData = [
      ChartData("Solar", solar, Colors.orange),
      ChartData("Load", load, Colors.deepPurple),
      ChartData("Export", export, Colors.green),
      ChartData("Import", import, Colors.redAccent),
    ];

    return SizedBox(
      height: 200,
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          barTouchData: BarTouchData(enabled: false),
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(
              sideTitles: SideTitles(showTitles: true),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  return Text(chartData[value.toInt()].label);
                },
                interval: 1,
              ),
            ),
          ),
          borderData: FlBorderData(show: false),
          barGroups: chartData.asMap().entries.map((entry) {
            int i = entry.key;
            ChartData data = entry.value;
            return BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: data.value,
                  color: data.color,
                  width: 20,
                  borderRadius: BorderRadius.circular(4),
                )
              ],
            );
          }).toList(),
        ),
      ),
    );
  }
}

class ChartData {
  final String label;
  final double value;
  final Color color;

  ChartData(this.label, this.value, this.color);
}
