import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  final user = FirebaseAuth.instance.currentUser;
  final storage = FirebaseStorage.instance;
  List<String> months = [];
  Map<String, String> reportUrls = {};
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchAvailableReports();
  }

  Future<void> fetchAvailableReports() async {
    if (user == null) return;
    final path = 'reports/${user!.uid}/';

    try {
      final result = await storage.ref(path).listAll();
      for (var item in result.items) {
        final name = item.name; // e.g., 2024-06.pdf
        final url = await item.getDownloadURL();
        final monthKey = name.replaceAll('.pdf', '');
        reportUrls[monthKey] = url;
        months.add(monthKey);
      }
    } catch (e) {
      debugPrint('Error fetching reports: $e');
    }

    setState(() {
      isLoading = false;
    });
  }

  Future<void> _openUrl(String url) async {
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Could not open PDF link")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Monthly Reports"),
        centerTitle: true,
        elevation: 1,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : months.isEmpty
          ? const Center(child: Text("No reports available yet."))
          : ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: months.length,
        separatorBuilder: (_, __) => const Divider(),
        itemBuilder: (context, index) {
          final month = months[index];
          final parsedDate = DateFormat("yyyy-MM").parse(month);
          final displayMonth = DateFormat("MMMM yyyy").format(parsedDate);
          return ListTile(
            leading: const Icon(Icons.picture_as_pdf, color: Colors.red),
            title: Text("$displayMonth Report"),
            trailing: const Icon(Icons.download),
            onTap: () => _openUrl(reportUrls[month]!),
          );
        },
      ),
    );
  }
}
