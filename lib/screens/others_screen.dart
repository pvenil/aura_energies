import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:glassmorphism/glassmorphism.dart';
import 'package:carousel_slider/carousel_slider.dart';

class OthersScreen extends StatelessWidget {
  const OthersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final items = [
      {
        "title": "ROI Tracker",
        "icon": Icons.trending_up,
        "route": "/roi",
        "color": Colors.green,
      },
      {
        "title": "Service & AMC",
        "icon": Icons.build,
        "route": "/service",
        "color": Colors.orange,
      },
      {
        "title": "Site Info",
        "icon": Icons.home,
        "route": "/siteinfo",
        "color": Colors.blue,
      },
      {
        "title": "Settings",
        "icon": Icons.settings,
        "route": "/settings",
        "color": Colors.grey,
      },
      {
        "title": "Monthly PDF Reports",
        "icon": Icons.picture_as_pdf,
        "route": "/reports",
        "color": Colors.redAccent,
      },
    ];

    final didYouKnowFacts = [
      "Solar panels can last over 25 years with minimal maintenance.",
      "1 kW of solar saves about 1.5 tons of CO₂ per year.",
      "India ranks among the top 5 countries in solar deployment.",
      "Your rooftop can save up to ₹20,000 annually in electricity.",
      "Solar power is now cheaper than coal in many regions.",
    ];

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Other Features", style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 1,
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          ...items.map((item) => Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: GestureDetector(
              onTap: () => context.push(item['route'] as String),
              child: GlassmorphicContainer(
                width: double.infinity,
                height: 90,
                borderRadius: 20,
                blur: 20,
                alignment: Alignment.center,
                border: 1,
                linearGradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.white.withOpacity(0.15),
                    Colors.white.withOpacity(0.05),
                  ],
                ),
                borderGradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    (item['color'] as Color).withOpacity(0.5),
                    Colors.white.withOpacity(0.1),
                  ],
                ),
                child: ListTile(
                  leading: Icon(item['icon'] as IconData, color: item['color'] as Color),
                  title: Text(item['title'] as String, style: const TextStyle(fontWeight: FontWeight.bold)),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                ),
              ),
            ),
          )),
          const SizedBox(height: 30),
          const Text("⚡ Did You Know?", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          CarouselSlider(
            options: CarouselOptions(
              height: 100,
              autoPlay: true,
              enlargeCenterPage: true,
              viewportFraction: 0.9,
              aspectRatio: 2.0,
              autoPlayInterval: const Duration(seconds: 5),
            ),
            items: didYouKnowFacts.map((fact) {
              return Builder(
                builder: (BuildContext context) {
                  return Container(
                    padding: const EdgeInsets.all(16),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color: Colors.amber.shade50,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.amber.shade200),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.lightbulb, size: 30, color: Colors.orange),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            fact,
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                          ),
                        )
                      ],
                    ),
                  );
                },
              );
            }).toList(),
          )
        ],
      ),
    );
  }
}
