import 'dart:ui';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:intl/intl.dart';

class AIScreen extends StatefulWidget {
  const AIScreen({Key? key}) : super(key: key);

  @override
  State<AIScreen> createState() => _AIScreenState();
}

class _AIScreenState extends State<AIScreen> {
  // --- Live Data State ---
  double _solarWatts = 0.0;
  double _loadWatts = 4000.0; // Static 4kW (4000W) to match Dashboard
  double _voltage = 230.0;    // Added for Grid Outage logic
  DateTime? _lastSyncTime;

  // --- AI Engine State ---
  List<Map<String, dynamic>> _activeAlerts = [];
  String _activeAppliance = "Analyzing...";
  String _energyType = "Calculating...";
  Timer? _engineTimer;

  @override
  void initState() {
    super.initState();
    _startLiveDataStream();

    // The "Heartbeat" Timer: Evaluates the system every 10 seconds
    _engineTimer = Timer.periodic(const Duration(seconds: 10), (timer) {
      _runAIEngine();
    });
  }

  @override
  void dispose() {
    _engineTimer?.cancel();
    super.dispose();
  }

  /// ==============================
  /// 1. DATA STREAM (Listening to ESP32)
  /// ==============================
  void _startLiveDataStream() {
    final ref = FirebaseDatabase.instance.ref('AuraEnergies');

    ref.onValue.listen((event) {
      final data = event.snapshot.value;
      if (data is Map) {
        setState(() {
          _solarWatts = (data['LiveGeneration'] ?? 0).toDouble();
          _voltage = (data['GridVoltage'] ?? 230.0).toDouble();
          _lastSyncTime = DateTime.now();
        });
        // Run AI immediately when new data hits
        _runAIEngine();
      }
    });
  }

  /// ==============================
  /// 2. THE AI LOGIC ENGINE
  /// ==============================
  void _runAIEngine() {
    final now = DateTime.now();
    List<Map<String, dynamic>> newAlerts = [];

    // --- A. Appliance Detection ---
    _activeAppliance = _detectAppliance(_loadWatts, now);

    // --- B. Energy Personality ---
    double totalEnergy = _solarWatts + _loadWatts;
    double solarPercent = totalEnergy > 0 ? (_solarWatts / totalEnergy) * 100 : 0;
    double gridPercent = totalEnergy > 0 ? (_loadWatts / totalEnergy) * 100 : 0;
    double exportPercent = _solarWatts > _loadWatts ? ((_solarWatts - _loadWatts) / _solarWatts) * 100 : 0;

    _energyType = _getEnergyPersonality(
      solarUsedPercent: solarPercent,
      gridUsedPercent: gridPercent,
      exportPercent: exportPercent,
    );

    // --- C. ANOMALY DETECTION (Your Premium Alerts) ---
    bool isOffline = false;

    // Condition 1: Inverter Offline
    if (_lastSyncTime == null || now.difference(_lastSyncTime!).inMinutes >= 5) {
      isOffline = true;
      newAlerts.add({
        'title': 'Inverter Offline',
        'desc': 'No data received for over 5 minutes. Please check your Wi-Fi connection or power supply to the ESP32 module.',
        'severity': 'critical',
        'timestamp': (_lastSyncTime ?? now).millisecondsSinceEpoch,
      });
    }

    if (!isOffline) {
      // Condition 2: Grid Outage
      if (_voltage < 100) {
        newAlerts.add({
          'title': 'Grid Outage Detected',
          'desc': 'Incoming AC grid voltage has dropped to ${_voltage.toStringAsFixed(0)}V. Home is running entirely on solar and battery backup.',
          'severity': 'critical',
          'timestamp': now.millisecondsSinceEpoch,
        });
      }

      // Condition 3: High Consumption
      if (_loadWatts > (_solarWatts + 1500)) { // 1500W = 1.5kW difference
        newAlerts.add({
          'title': 'High Consumption Alert',
          'desc': 'Your energy usage (${(_loadWatts/1000).toStringAsFixed(1)} kW) is significantly higher than solar generation (${(_solarWatts/1000).toStringAsFixed(1)} kW). Consider reducing load.',
          'severity': 'warning',
          'timestamp': now.millisecondsSinceEpoch,
        });
      }

      // Condition 4: Panel Maintenance / Dust Detection
      if (now.hour >= 10 && now.hour <= 15 && _solarWatts < 1000 && _solarWatts > 0) {
        newAlerts.add({
          'title': 'Panel Maintenance Recommended',
          'desc': 'Solar output is unusually low for this time of day. Please check the panels for accumulated dust, debris, or shading.',
          'severity': 'warning',
          'timestamp': now.millisecondsSinceEpoch,
        });
      }

      // Condition 5: Peak Efficiency (Positive Reinforcement)
      if (_solarWatts >= 8000) { // 8000W = 8.0kW
        newAlerts.add({
          'title': 'Peak Efficiency',
          'desc': 'Your solar array is generating maximum power. Great time to run heavy appliances like washing machines or ACs!',
          'severity': 'positive',
          'timestamp': now.millisecondsSinceEpoch,
        });
      }
    }

    setState(() {
      _activeAlerts = newAlerts;
    });
  }

  /// ==============================
  /// 3. HELPER FUNCTIONS
  /// ==============================
  String _detectAppliance(double load, DateTime time) {
    if (load > 2000 && time.hour >= 9 && time.hour <= 17) {
      return "Air Conditioner ❄️";
    } else if (load > 1200 && time.hour >= 6 && time.hour <= 9) {
      return "Washing Machine 🧺";
    } else if (load > 300 && load < 800 && time.hour >= 18 && time.hour <= 22) {
      return "Heavy Lighting 💡";
    } else if (load > 100 && load < 300) {
      return "Refrigerator 🧊";
    } else {
      return "Mixed Base Load 🔌";
    }
  }

  String _getEnergyPersonality({required double solarUsedPercent, required double gridUsedPercent, required double exportPercent}) {
    if (solarUsedPercent > 75 && exportPercent > 20) {
      return "Energy Warrior 💪";
    } else if (solarUsedPercent > 50) {
      return "Balanced Saver 🧘";
    } else if (gridUsedPercent > 60 && gridUsedPercent <= 80) {
      return "Grid Dependent 😬";
    } else if (gridUsedPercent > 80) {
      return "Energy Vampire 🧛";
    } else {
      return "Eco Ghost 👻";
    }
  }

  Color _severityColor(String severity) {
    switch (severity) {
      case 'critical':
        return Colors.redAccent;
      case 'warning':
        return Colors.orangeAccent;
      case 'positive':
        return Colors.green; // Added for Peak Efficiency
      default:
        return Colors.grey;
    }
  }

  IconData _severityIcon(String severity) {
    switch (severity) {
      case 'critical':
        return Icons.error_outline;
      case 'positive':
        return Icons.eco_rounded; // Added for Peak Efficiency
      case 'warning':
      default:
        return Icons.warning_amber_rounded;
    }
  }

  Widget _glassCard({required Widget child}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 15.0, sigmaY: 15.0),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 10),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.4),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withOpacity(0.5)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  spreadRadius: 2,
                )
              ]
          ),
          child: child,
        ),
      ),
    );
  }

  /// ==============================
  /// 4. UI BUILDER
  /// ==============================
  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final timeString = "${now.hour}:${now.minute.toString().padLeft(2, '0')}";

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text("AI Insights", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFE6F0FF), Color(0xFFFFFFFF)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: ListView(
            children: [
              // --- Appliance Prediction Card ---
              _glassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("🔌 AI Appliance Prediction", style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                    const SizedBox(height: 10),
                    Text(
                      _activeAppliance,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.deepPurple.shade700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text("Current Load: ${(_loadWatts / 1000).toStringAsFixed(1)} kW @ $timeString",
                        style: const TextStyle(fontSize: 13, color: Colors.black87)),
                  ],
                ),
              ),

              // --- Gamification Card ---
              _glassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("🌱 Your Energy Personality", style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                    const SizedBox(height: 10),
                    Text(
                      _energyType,
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.green.shade800),
                    ),
                    const SizedBox(height: 4),
                    const Text("Calculated live based on Solar vs Grid usage",
                        style: TextStyle(fontSize: 13, color: Colors.black87)),
                  ],
                ),
              ),

              const SizedBox(height: 10),

              // --- Smart Alerts Header ---
              const Padding(
                padding: EdgeInsets.only(top: 10.0, left: 6),
                child: Text("🔔 Smart Alerts", style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
              ),

              // --- Smart Alerts List ---
              if (_activeAlerts.isNotEmpty)
                ..._activeAlerts.map((alert) {
                  final date = DateTime.fromMillisecondsSinceEpoch(alert['timestamp']);
                  final formatted = DateFormat('MMM d, h:mm a').format(date);
                  return _glassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              _severityIcon(alert['severity']),
                              color: _severityColor(alert['severity']),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(alert['title'],
                                  style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: _severityColor(alert['severity']))),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(alert['desc'], style: const TextStyle(fontSize: 14, color: Colors.black87)),
                        const SizedBox(height: 12),
                        Align(
                          alignment: Alignment.centerRight,
                          child: Text(formatted, style: const TextStyle(fontSize: 11, color: Colors.black54)),
                        ),
                      ],
                    ),
                  );
                }).toList()
              else
                _glassCard(
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.check_circle_outline, color: Colors.green),
                          SizedBox(width: 8),
                          Text("✅ All systems healthy",
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.green)),
                        ],
                      ),
                      SizedBox(height: 10),
                      Text("Solar generation is optimal. No anomalies detected in the power grid.", style: TextStyle(color: Colors.black87)),
                      SizedBox(height: 8),
                      Text("Tip: Check back during peak hours to see AI insights.", style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic, color: Colors.black54)),
                    ],
                  ),
                ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}