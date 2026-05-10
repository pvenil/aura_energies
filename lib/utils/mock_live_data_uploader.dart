import 'dart:async';
import 'dart:math';
import 'package:firebase_database/firebase_database.dart';

class LiveDataMock {
  final _db = FirebaseDatabase.instance;
  final _rand = Random();

  void startMocking() {
    Timer.periodic(const Duration(seconds: 5), (_) => _pushMock());
  }

  void _pushMock() async {
    final userId = "user123"; // Replace with your actual test ID
    final now = DateTime.now().millisecondsSinceEpoch;

    final gen = 1800 + _rand.nextInt(400); // 1800–2200W
    final load = 2000 + _rand.nextInt(700); // 2000–2700W
    final exp = max(0, gen - load);
    final imp = max(0, load - gen);
    final curr = (gen / 230).clamp(5, 12);

    await _db.ref("users/$userId/liveStats").set({
      "generation": gen,
      "load": load,
      "export": exp,
      "import": imp,
      "voltage": 230,
      "current": double.parse(curr.toStringAsFixed(2)),
      "timestamp": now
    });
  }
}
