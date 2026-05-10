import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

class SiteInfoScreen extends StatelessWidget {
  const SiteInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userId = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Site Info", style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 1,
        centerTitle: true,
      ),
      body: FutureBuilder<DocumentSnapshot>(
        future: FirebaseFirestore.instance.collection('siteInfo').doc(userId).get(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          if (!snapshot.data!.exists) return const Center(child: Text("Site info not available"));

          final data = snapshot.data!.data() as Map<String, dynamic>;

          final installDate = DateTime.parse(data['installationDate']);
          final warrantyYears = data['warrantyYears'] ?? 25;
          final warrantyEnd = DateFormat('yyyy-MM-dd').format(
            installDate.add(Duration(days: warrantyYears * 365)),
          );

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _sectionTitle("📦 Panel Info"),
              InfoRow(label: "Panel Type", value: data['panelType'] ?? "-"),
              InfoRow(label: "Capacity", value: "${data['panelCapacity']} kW"),
              const SizedBox(height: 16),

              _sectionTitle("⚙️ Inverter Info"),
              InfoRow(label: "Inverter", value: data['inverterType'] ?? "-"),
              const SizedBox(height: 16),

              _sectionTitle("🛠 Installation"),
              InfoRow(label: "Installed On", value: DateFormat('yMMMMd').format(installDate)),
              InfoRow(label: "Warranty Valid Till", value: warrantyEnd),

              if (data['imageUrl'] != null) ...[
                const SizedBox(height: 24),
                _sectionTitle("📷 Rooftop View"),
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.network(
                    data['imageUrl'],
                    height: 200,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
    );
  }
}

class InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const InfoRow({super.key, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: Colors.black54),
            ),
          ),
          Text(
            value,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black),
          ),
        ],
      ),
    );
  }
}