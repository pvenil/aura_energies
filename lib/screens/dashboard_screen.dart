import 'package:flutter/material.dart';
import 'package:aura_energies/widgets/solar_generation_chart.dart';
import 'package:lottie/lottie.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:geolocator/geolocator.dart';
import '../../services/weather_service.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final List<bool> _selectedToggle = [true, false, false];
  String _selectedType = 'day';

  // Live Power Variables (in kW)
  double _solar = 0.0;
  double _load = 4.0; // Static load for the demo to demonstrate Grid flow
  double _export = 0.0;
  double _import = 0.0;

  // System Health Variables
  double _voltage = 230.0; // Standard Home AC Voltage
  double _current = 0.0;

  // Weather Variables
  String _weatherCity = '';
  String _weatherEmoji = '⛅';
  String _weatherMessage = 'Fetching forecast...';

  @override
  void initState() {
    super.initState();
    _fetchSolarData();
    _fetchWeather();
  }

  /// ==============================
  /// FIREBASE LIVE HARDWARE DATA
  /// ==============================
  void _fetchSolarData() {
    // Listening to the exact path your ESP32 is writing to
    final ref = FirebaseDatabase.instance.ref('AuraEnergies/LiveGeneration');

    ref.onValue.listen((event) {
      final data = event.snapshot.value;

      if (data != null) {
        // ESP32 sends Watts (e.g., 10000.0), so we cast it safely
        double solarWatts = (data as num).toDouble();

        // Convert to Kilowatts for the UI (e.g., 10.0 kW)
        double solarKW = solarWatts / 1000.0;

        setState(() {
          _solar = solarKW;

          // -----------------------------------------
          // THE BI-DIRECTIONAL GRID MATH
          // -----------------------------------------
          if (_solar > _load) {
            // Generating more than we use -> Export the extra
            _export = _solar - _load;
            _import = 0.0;
          } else {
            // Using more than we generate -> Import the difference
            _import = _load - _solar;
            _export = 0.0;
          }

          // Dynamic System Health Math (I = P/V)
          _current = solarWatts / _voltage;
        });
      }
    });
  }

  /// ==============================
  /// WEATHER
  /// ==============================
  Future<void> _fetchWeather() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;

    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.deniedForever ||
          permission == LocationPermission.denied) {
        return;
      }
    }

    Position position = await Geolocator.getCurrentPosition();
    final weatherService = WeatherService();
    final result = await weatherService.fetchWeather(
        position.latitude, position.longitude);

    setState(() {
      _weatherCity = result.city;
      _weatherEmoji = result.emoji;
      _weatherMessage = result.message;
    });
  }

  /// ==============================
  /// CALCULATIONS
  /// ==============================
  double calculateCO2(double solarKW) {
    return solarKW * 0.82;
  }

  double calculateTrees(double co2) {
    return co2 / 21;
  }

  double calculateSavings(double solarKW) {
    return solarKW * 7; // ₹7 per unit saved
  }

  /// ==============================
  /// TOGGLE BUTTON
  /// ==============================
  void _onTogglePressed(int index) {
    setState(() {
      for (int i = 0; i < _selectedToggle.length; i++) {
        _selectedToggle[i] = i == index;
      }
      _selectedType = ['day', 'week', 'month'][index];
    });
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final greeting = now.hour < 12
        ? 'Good Morning'
        : now.hour < 17
        ? 'Good Afternoon'
        : 'Good Evening';

    final co2Saved = calculateCO2(_solar);
    final trees = calculateTrees(co2Saved);
    final savings = calculateSavings(_solar);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Aura Energies"),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          /// HEADER
          Container(
            margin: const EdgeInsets.only(bottom: 24),
            child: Stack(
              alignment: Alignment.center,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Lottie.asset(
                    'assets/animations/solar_scene.json',
                    fit: BoxFit.cover,
                    height: 220,
                    width: double.infinity,
                  ),
                ),
                Positioned(
                  top: 30,
                  child: Column(
                    children: [
                      Text(
                        "⚡ ${_solar.toStringAsFixed(1)} kW",
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        "Live Generation",
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          /// WEATHER
          if (_weatherCity.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("$_weatherEmoji  $_weatherCity",
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(_weatherMessage),
                ],
              ),
            ),

          Text("$greeting, Atom 👋",
              style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600)),

          const SizedBox(height: 16),

          /// POWER FLOW
          const Text("Live Power Flow",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),

          _statCard(Icons.flash_on, "Solar Generation",
              "${_solar.toStringAsFixed(1)} kW", Colors.orange),
          _statCard(Icons.home, "Home Load",
              "${_load.toStringAsFixed(1)} kW", Colors.deepPurple),
          _statCard(Icons.upload, "Exported to Grid",
              "${_export.toStringAsFixed(1)} kW", Colors.green),
          _statCard(Icons.download, "Imported from Grid",
              "${_import.toStringAsFixed(1)} kW", Colors.redAccent),

          const SizedBox(height: 24),

          /// ENVIRONMENT
          const Text("Environmental Impact",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),

          _impactCard("CO₂ Saved", "${co2Saved.toStringAsFixed(1)} kg",
              'assets/animations/co2.json'),
          const SizedBox(height: 12),
          _impactCard("Trees Equivalent", trees.toStringAsFixed(1),
              'assets/animations/tree.json'),

          const SizedBox(height: 24),

          /// SYSTEM HEALTH
          const Text("System Health",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          _healthCard(),

          const SizedBox(height: 24),

          /// SAVINGS
          const Text("Savings Overview",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.yellow.shade50,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                SizedBox(
                    height: 60,
                    width: 60,
                    child: Lottie.asset('assets/animations/spark.json')),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Today's Savings"),
                    const SizedBox(height: 4),
                    Text("₹${savings.toStringAsFixed(0)}",
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 18)),
                  ],
                )
              ],
            ),
          ),

          const SizedBox(height: 24),

          /// CHART
          const Text("Generation Summary",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),

          ToggleButtons(
            isSelected: _selectedToggle,
            onPressed: _onTogglePressed,
            children: const [
              Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Text("Day")),
              Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Text("Week")),
              Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Text("Month")),
            ],
          ),
          const SizedBox(height: 16),
          SolarGenerationChart(
            type: _selectedType,
            solar: _solar,
            load: _load,
            export: _export,
            import: _import,
          ),
        ],
      ),
    );
  }

  /// STAT CARD
  Widget _statCard(IconData icon, String title, String value, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 16),
          Expanded(child: Text(title)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  /// IMPACT CARD
  Widget _impactCard(String label, String value, String animation) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          SizedBox(
              height: 120, width: 120, child: Lottie.asset(animation)),
          const SizedBox(width: 20),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value,
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold)),
              Text(label),
            ],
          )
        ],
      ),
    );
  }

  /// HEALTH CARD
  Widget _healthCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Text("Inverter: "),
              Icon(Icons.check_box, color: Colors.green, size: 18),
              Text(" Online", style: TextStyle(fontWeight: FontWeight.w500)),
            ],
          ),
          const SizedBox(height: 4),
          const Text("Last Sync: Just now"),
          Text("Voltage: ${_voltage.toStringAsFixed(0)}V"),
          Text("Current: ${_current.toStringAsFixed(1)}A"),
        ],
      ),
    );
  }
}