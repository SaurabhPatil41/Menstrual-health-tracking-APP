import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:url_launcher/url_launcher.dart';

class HealthInsightsPage extends StatelessWidget {
  const HealthInsightsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Health Insights'),
        backgroundColor: Colors.pink,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Health Insights',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),

              const Text(
                'Personalized Insights',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              const Card(
                elevation: 5,
                child: Padding(
                  padding: EdgeInsets.all(8),
                  child: Row(
                    children: [
                      Icon(Icons.insights, size: 40, color: Colors.pink),
                      SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Cycle Regularity',
                                style: TextStyle(
                                    fontSize: 14, fontWeight: FontWeight.bold)),
                            Text('Your cycle is regular, lasting around 28 days.',
                                style: TextStyle(fontSize: 12)),
                            SizedBox(height: 5),
                            Text(
                              'Tip: Maintain a balanced diet to promote hormonal balance.',
                              style: TextStyle(
                                  fontSize: 10, fontStyle: FontStyle.italic),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              const Text(
                'Articles and Resources',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              _buildResourceCard(
                'Understanding Menstrual Health in India',
                'Systematic review of menstrual practices, access to hygiene, and educational gaps in India',
                'https://journals.plos.org/plosone/article?id=10.1371/journal.pone.0232935',
              ),
              const SizedBox(height: 10),
              _buildResourceCard(
                'Menstrual Cycle: What Normal,Whats Not',
                'Insights into typical menstrual cycle patterns and when to seek medical advice',
                'http://mayoclinic.org/healthy-lifestyle/womens-health/in-depth/menstrual-cycle/art-20047186',
              ),
              const SizedBox(height: 10),
              _buildResourceCard(
                'Menstruation | Period  medlineplus',
                'Comprehensive information about menstruation, its phases, and related health considerations.',
                'https://medlineplus.gov/menstruation.html',
              ),
              const SizedBox(height: 10),
              _buildResourceCard(
                'Polycystic Ovary Syndrome',
                'An in-depth review of PCOS, its underlying causes, and current management strategies.',
                'https://pmc.ncbi.nlm.nih.gov/articles/PMC9964744/',
              ),
              const SizedBox(height: 10),
              _buildResourceCard(
                'WHO Fact Sheet on Polycystic Ovary Syndrome',
                'Overview of PCOS, its impact on womens health, and global health perspectives',
                'https://www.who.int/news-room/fact-sheets/detail/polycystic-ovary-syndrome',
              ),
              const SizedBox(height: 20),

              const Text(
                'Health Trends',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              _buildLineChart(),
              const SizedBox(height: 20),
              _buildBarChart(),
              const SizedBox(height: 20),

              const Text(
                'Health Risk Assessment',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              _buildAssessmentCard(
                context,
                'Evaluate Cycle Irregularities',
                'Take a quick assessment to check for potential issues.',
                [
                  'Do your periods come irregularly?',
                  'Do you experience frequent spotting?',
                  'Do you miss periods often?'
                ],
              ),
              const SizedBox(height: 10),
              _buildAssessmentCard(
                context,
                'Hormonal Imbalance Symptoms',
                'Answer a few questions to assess possible imbalances.',
                [
                  'Do you experience sudden mood swings?',
                  'Do you feel fatigued regularly?',
                  'Have you noticed increased acne or hair loss?'
                ],
              ),
              const SizedBox(height: 10),
              _buildAdviceCard(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResourceCard(String title, String description, String url) {
    return InkWell(
      onTap: () async {
        final Uri uri = Uri.parse(url);
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        } else {
          debugPrint('Could not launch $url');
        }
      },
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 5),
              Text(description, style: const TextStyle(fontSize: 16)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAssessmentCard(
    BuildContext context,
    String title,
    String description,
    List<String> questions,
  ) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: InkWell(
        onTap: () async {
          int yesCount = 0;

          for (String question in questions) {
            final result = await showDialog<bool>(
              context: context,
              builder: (ctx) => AlertDialog(
                title: Text(title),
                content: Text(question),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: const Text("No")),
                  TextButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      child: const Text("Yes")),
                ],
              ),
            );
            if (result == true) yesCount++;
          }

          String riskLevel;
          if (yesCount == 0) {
            riskLevel = 'Low';
          } else if (yesCount == 1) {
            riskLevel = 'Medium';
          } else {
            riskLevel = 'High';
          }

          showDialog(
            context: context,
            builder: (_) => AlertDialog(
              title: const Text('Assessment Result'),
              content: Text('Your risk level is: $riskLevel'),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('OK'))
              ],
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style:
                      const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 5),
              Text(description, style: const TextStyle(fontSize: 16)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAdviceCard(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: InkWell(
        onTap: () {
          showModalBottomSheet(
            context: context,
            shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(top: Radius.circular(15))),
            builder: (_) => Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Text(
                    'Advice for Irregularities',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 10),
                  Text(
                    'If you feel irregularities in your cycle, consider tracking it regularly and consult a gynecologist.',
                    style: TextStyle(fontSize: 16),
                  ),
                ],
              ),
            ),
          );
        },
        child: const Padding(
          padding: EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Feeling Uncertain?',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 5),
              Text(
                'Tap here for some advice regarding irregular cycles.',
                style: TextStyle(fontSize: 16),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLineChart() {
    return SizedBox(
      height: 200,
      child: LineChart(
        LineChartData(
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(
              sideTitles: SideTitles(showTitles: true),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(showTitles: true),
            ),
          ),
          borderData: FlBorderData(show: true),
          gridData: FlGridData(show: true),
          lineBarsData: [
            LineChartBarData(
              spots: const [
                FlSpot(0, 1),
                FlSpot(1, 3),
                FlSpot(2, 2),
                FlSpot(3, 5),
                FlSpot(4, 4),
                FlSpot(5, 6),
                FlSpot(6, 5),
              ],
              isCurved: true,
              dotData: FlDotData(show: false),
              belowBarData: BarAreaData(show: false),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBarChart() {
    return SizedBox(
      height: 200,
      child: BarChart(
        BarChartData(
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(
              sideTitles: SideTitles(showTitles: true),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(showTitles: true),
            ),
          ),
          barGroups: [
            BarChartGroupData(
              x: 0,
              barRods: [BarChartRodData(toY: 5, color: Colors.pink)],
            ),
            BarChartGroupData(
              x: 1,
              barRods: [BarChartRodData(toY: 3, color: Colors.pink)],
            ),
            BarChartGroupData(
              x: 2,
              barRods: [BarChartRodData(toY: 4, color: Colors.pink)],
            ),
            BarChartGroupData(
              x: 3,
              barRods: [BarChartRodData(toY: 6, color: Colors.pink)],
            ),
            BarChartGroupData(
              x: 4,
              barRods: [BarChartRodData(toY: 2, color: Colors.pink)],
            ),
          ],
        ),
      ),
    );
  }
}
