import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ServiceScreen extends StatefulWidget {
  const ServiceScreen({super.key});

  @override
  State<ServiceScreen> createState() => _ServiceScreenState();
}

class _ServiceScreenState extends State<ServiceScreen> {
  final _controller = TextEditingController();
  bool _loading = false;

  Future<void> _submitTicket() async {
    final user = FirebaseAuth.instance.currentUser;
    final issue = _controller.text.trim();
    if (issue.isEmpty || user == null) return;

    setState(() => _loading = true);
    final ticketId = DateTime.now().millisecondsSinceEpoch.toString();

    await FirebaseFirestore.instance.collection('tickets').doc(ticketId).set({
      'userId': user.uid,
      'issue': issue,
      'status': 'In Progress',
      'createdAt': DateTime.now(),
    });

    _controller.clear();
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final userId = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      appBar: AppBar(title: const Text("Service & AMC")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text("Raise a New Ticket", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            TextField(
              controller: _controller,
              decoration: const InputDecoration(
                hintText: "Describe the issue...",
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: _loading ? null : _submitTicket,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                foregroundColor: Colors.white,
              ),
              child: _loading ? const CircularProgressIndicator() : const Text("Submit"),
            ),
            const SizedBox(height: 30),
            const Divider(),
            const SizedBox(height: 10),
            const Text("Your Tickets", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Expanded(
              child: StreamBuilder(
                stream: FirebaseFirestore.instance
                    .collection('tickets')
                    .where('userId', isEqualTo: userId)
                    .orderBy('createdAt', descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const Text("Loading...");
                  final docs = snapshot.data!.docs;
                  if (docs.isEmpty) return const Text("No tickets raised.");
                  return ListView.builder(
                    itemCount: docs.length,
                    itemBuilder: (_, index) {
                      final t = docs[index];
                      return Card(
                        child: ListTile(
                          title: Text(t['issue']),
                          subtitle: Text("Status: ${t['status']}"),
                          trailing: Text(
                            (t['createdAt'] as Timestamp).toDate().toLocal().toString().substring(0, 16),
                            style: const TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
