import 'package:flutter/material.dart';
import 'package:glassmorphism/glassmorphism.dart';
import 'package:fl_chart/fl_chart.dart';

class RoiScreen extends StatelessWidget {
  const RoiScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const systemCost = 180000.0; // ₹
    const totalUnitsGenerated = 3240.0; // kWh
    const costPerUnit = 7.0; // ₹
    const saved = totalUnitsGenerated * costPerUnit;
    const roiPercent = (saved / systemCost) * 100;
    const monthlySaving = 1500.0; // mock
    final breakEvenMonths = ((systemCost - saved) / monthlySaving).ceil();

    final List<double> roiHistory = [
      5, 10, 18, 25, 33, 40, 48, 56, 64, 71, 79, 86
    ]; // dummy monthly ROI progress

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("ROI Tracker", style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 1,
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text("Investment Overview", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),

          GlassmorphicContainer(
            width: double.infinity,
            height: 240,
            borderRadius: 20,
            blur: 15,
            alignment: Alignment.center,
            border: 1,
            linearGradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withOpacity(0.1),
                Colors.white.withOpacity(0.05),
              ],
            ),
            borderGradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.greenAccent.withOpacity(0.5),
                Colors.white.withOpacity(0.1),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  InfoRow(label: "System Cost", value: "₹180000"),
                  InfoRow(label: "Units Generated", value: "3240 kWh"),
                  InfoRow(label: "Total Saved", value: "₹22680"),
                  InfoRow(label: "Monthly Saving", value: "₹1500"),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),
          const Text("Recovery Progress", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),

          LinearProgressIndicator(
            value: roiPercent / 100,
            color: Colors.green,
            backgroundColor: Colors.grey[300],
            minHeight: 10,
          ),
          const SizedBox(height: 8),
          Text("${roiPercent.toStringAsFixed(1)}% of investment recovered",
              style: const TextStyle(fontWeight: FontWeight.w600)),

          const SizedBox(height: 24),
          Text("⏳ Break-even in ~$breakEvenMonths months",
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.orange)),

          const SizedBox(height: 30),
          const Text("📈 ROI Growth Chart", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),

          SizedBox(
            height: 200,
            child: LineChart(
              LineChartData(
                titlesData: FlTitlesData(
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: 1,
                      getTitlesWidget: (value, meta) {
                        return Text("M${value.toInt() + 1}", style: const TextStyle(fontSize: 10));
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      interval: 10,
                      getTitlesWidget: (value, meta) {
                        return Text("${value.toInt()}%", style: const TextStyle(fontSize: 10));
                      },
                    ),
                  ),
                  topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                gridData: FlGridData(show: true),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: List.generate(
                      roiHistory.length,
                          (index) => FlSpot(index.toDouble(), roiHistory[index]),
                    ),
                    isCurved: true,
                    color: Colors.blueAccent,
                    barWidth: 3,
                    dotData: FlDotData(show: true),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const InfoRow({super.key, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(child: Text(label, style: const TextStyle(fontSize: 16))),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        ],
      ),
    );
  }
}
