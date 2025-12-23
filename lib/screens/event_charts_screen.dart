// lib/screens/event_charts_screen.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class EventChartsScreen extends StatefulWidget {
  const EventChartsScreen({super.key});

  @override
  State<EventChartsScreen> createState() => _EventChartsScreenState();
}

class _EventChartsScreenState extends State<EventChartsScreen> {
  // Theme Colors (Cyber Mint Theme)
  final Color _cardColor = const Color(0xFF25252D); // Dark Grey Matte
  // Warna Aksen Baru: Mint Green
  final Color _accentColor = const Color(0xFF00F5D4);

  // Pie Chart State
  int touchedIndex = -1;

  // Chart Colors Palette (High Contrast)
  final List<Color> _chartColors = [
    const Color(0xFF00F5D4), // Mint (Main)
    const Color(0xFF9B5DE5), // Purple
    const Color(0xFFF15BB5), // Hot Pink
    const Color(0xFFFEE440), // Bright Yellow
    const Color(0xFF00BBF9), // Bright Blue
  ];

  Widget _buildGlassCard({required Widget child, required String title}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _cardColor, // Solid matte color looks cleaner here
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          child,
        ],
      ),
    );
  }

  Widget _buildIndicator(Color color, String text, bool isSquare) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            shape: isSquare ? BoxShape.rectangle : BoxShape.circle,
            color: color,
            borderRadius: isSquare ? BorderRadius.circular(4) : null,
          ),
        ),
        const SizedBox(width: 6),
        Text(text, style: const TextStyle(color: Colors.white70, fontSize: 12)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          'Event Analytics',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            // Dark Grey Gradient (Neutral base)
            colors: [Color(0xFF121212), Color(0xFF1E1E24)],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 90, 16, 20),
          child: Column(
            children: [
              // --- PIE CHART SECTION ---
              StreamBuilder<QuerySnapshot>(
                stream:
                    FirebaseFirestore.instance.collection('events').snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData)
                    return const Center(child: CircularProgressIndicator());

                  final categories = <String, int>{};
                  for (var doc in snapshot.data!.docs) {
                    final eventData = doc.data() as Map<String, dynamic>?;
                    String cat = eventData?['category'] ?? 'Unknown';
                    categories[cat] = (categories[cat] ?? 0) + 1;
                  }

                  final categoryKeys = categories.keys.toList();

                  return _buildGlassCard(
                    title: "Events Distribution",
                    child: Row(
                      children: [
                        Expanded(
                          child: AspectRatio(
                            aspectRatio: 1,
                            child: PieChart(
                              PieChartData(
                                pieTouchData: PieTouchData(
                                  touchCallback:
                                      (FlTouchEvent event, pieTouchResponse) {
                                    setState(() {
                                      if (!event.isInterestedForInteractions ||
                                          pieTouchResponse == null ||
                                          pieTouchResponse.touchedSection ==
                                              null) {
                                        touchedIndex = -1;
                                        return;
                                      }
                                      touchedIndex = pieTouchResponse
                                          .touchedSection!.touchedSectionIndex;
                                    });
                                  },
                                ),
                                borderData: FlBorderData(show: false),
                                sectionsSpace: 2,
                                centerSpaceRadius: 30, // Donut Style
                                sections: List.generate(categoryKeys.length, (
                                  i,
                                ) {
                                  final isTouched = i == touchedIndex;
                                  final fontSize = isTouched ? 18.0 : 12.0;
                                  final radius = isTouched ? 50.0 : 40.0;
                                  final key = categoryKeys[i];
                                  final value = categories[key]!;

                                  return PieChartSectionData(
                                    color:
                                        _chartColors[i % _chartColors.length],
                                    value: value.toDouble(),
                                    title:
                                        '${((value / snapshot.data!.docs.length) * 100).toStringAsFixed(0)}%',
                                    radius: radius,
                                    titleStyle: TextStyle(
                                      fontSize: fontSize,
                                      fontWeight: FontWeight.bold,
                                      color: Colors
                                          .black, // Dark text on bright colors
                                    ),
                                  );
                                }),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(categoryKeys.length, (i) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 4.0),
                              child: _buildIndicator(
                                _chartColors[i % _chartColors.length],
                                categoryKeys[i],
                                true,
                              ),
                            );
                          }),
                        ),
                      ],
                    ),
                  );
                },
              ),

              // --- BAR CHART SECTION ---
              StreamBuilder<QuerySnapshot>(
                stream:
                    FirebaseFirestore.instance.collection('events').snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const SizedBox.shrink();

                  final categories = <String, int>{};
                  for (var doc in snapshot.data!.docs) {
                    final eventData = doc.data() as Map<String, dynamic>?;
                    String cat = eventData?['category'] ?? 'Unknown';
                    categories[cat] = (categories[cat] ?? 0) + 1;
                  }
                  final sortedCategories = categories.entries.toList()
                    ..sort((a, b) => b.value.compareTo(a.value));

                  return _buildGlassCard(
                    title: "Event Frequency",
                    child: AspectRatio(
                      aspectRatio: 1.5,
                      child: BarChart(
                        BarChartData(
                          alignment: BarChartAlignment.spaceAround,
                          maxY: (sortedCategories.isNotEmpty
                                  ? sortedCategories.first.value.toDouble()
                                  : 0) +
                              2,
                          barTouchData: BarTouchData(
                            enabled: true,
                            touchTooltipData: BarTouchTooltipData(
                              getTooltipColor: (_) => Colors.white,
                              tooltipPadding: const EdgeInsets.all(8),
                              tooltipMargin: 8,
                              getTooltipItem:
                                  (group, groupIndex, rod, rodIndex) {
                                return BarTooltipItem(
                                  rod.toY.round().toString(),
                                  const TextStyle(
                                    color: Colors.black,
                                    fontWeight: FontWeight.bold,
                                  ),
                                );
                              },
                            ),
                          ),
                          titlesData: FlTitlesData(
                            show: true,
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 30,
                                getTitlesWidget:
                                    (double value, TitleMeta meta) {
                                  if (value.toInt() >= 0 &&
                                      value.toInt() < sortedCategories.length) {
                                    return Padding(
                                      padding: const EdgeInsets.only(
                                        top: 8.0,
                                      ),
                                      child: Text(
                                        sortedCategories[value.toInt()].key,
                                        style: const TextStyle(
                                          color: Colors.white70,
                                          fontSize: 10,
                                        ),
                                      ),
                                    );
                                  }
                                  return const Text('');
                                },
                              ),
                            ),
                            leftTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 30,
                                interval: 1,
                                getTitlesWidget: (value, meta) => Text(
                                  value.toInt().toString(),
                                  style: const TextStyle(
                                    color: Colors.grey,
                                    fontSize: 10,
                                  ),
                                ),
                              ),
                            ),
                            topTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            rightTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                          ),
                          gridData: FlGridData(
                            show: true,
                            checkToShowHorizontalLine: (value) =>
                                value % 1 == 0,
                            getDrawingHorizontalLine: (value) =>
                                FlLine(color: Colors.white10, strokeWidth: 1),
                            drawVerticalLine: false,
                          ),
                          borderData: FlBorderData(show: false),
                          barGroups: sortedCategories.asMap().entries.map((e) {
                            return BarChartGroupData(
                              x: e.key,
                              barRods: [
                                BarChartRodData(
                                  toY: e.value.value.toDouble(),
                                  // Gradient Mint ke Blue
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFF00F5D4), // Mint
                                      Color(0xFF00BBF9), // Blue
                                    ],
                                    begin: Alignment.bottomCenter,
                                    end: Alignment.topCenter,
                                  ),
                                  width: 16,
                                  borderRadius: const BorderRadius.only(
                                    topLeft: Radius.circular(6),
                                    topRight: Radius.circular(6),
                                  ),
                                ),
                              ],
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  );
                },
              ),

              // --- RATINGS SECTION ---
              _buildGlassCard(
                title: "My Teacher Ratings",
                child: SizedBox(
                  height: 250,
                  child: StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('ratings')
                        .where(
                          'teacher_id',
                          isEqualTo: FirebaseAuth.instance.currentUser?.uid,
                        )
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData)
                        return const Center(child: CircularProgressIndicator());

                      final ratings = snapshot.data!.docs;
                      if (ratings.isEmpty)
                        return const Center(
                          child: Text(
                            "No ratings yet.",
                            style: TextStyle(color: Colors.grey),
                          ),
                        );

                      double average = ratings
                              .map(
                                (doc) => (doc.data()
                                    as Map<String, dynamic>)['stars'] as int,
                              )
                              .reduce((a, b) => a + b) /
                          ratings.length;

                      return Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                average.toStringAsFixed(1),
                                style: TextStyle(
                                  color: _accentColor, // Use Mint Accent
                                  fontSize: 48,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: List.generate(
                                      5,
                                      (index) => Icon(
                                        index < average.round()
                                            ? Icons.star
                                            : Icons.star_border,
                                        color: Colors.amber, // Tetap Amber/Gold
                                        size: 20,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    '${ratings.length} Reviews',
                                    style: const TextStyle(color: Colors.grey),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const Divider(color: Colors.white24, height: 30),
                          Expanded(
                            child: ListView.builder(
                              itemCount: ratings.length,
                              itemBuilder: (context, index) {
                                final data = ratings[index].data()
                                    as Map<String, dynamic>;
                                return ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  leading: CircleAvatar(
                                    backgroundColor: _accentColor.withOpacity(
                                      0.2,
                                    ),
                                    child: Text(
                                      data['stars'].toString(),
                                      style: TextStyle(
                                        color: _accentColor,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  title: Row(
                                    children: List.generate(
                                      5,
                                      (i) => Icon(
                                        i < data['stars']
                                            ? Icons.star
                                            : Icons.star_border,
                                        color: Colors.amber,
                                        size: 14,
                                      ),
                                    ),
                                  ),
                                  subtitle: Text(
                                    data['description'] ?? 'No comment',
                                    style: const TextStyle(
                                      color: Colors.white70,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
