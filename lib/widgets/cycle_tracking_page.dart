import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart'; // To open YouTube links
import 'package:shared_preferences/shared_preferences.dart';

class CycleTrackingPage extends StatefulWidget {
  const CycleTrackingPage({super.key});

  @override
  _CycleTrackingPageState createState() => _CycleTrackingPageState();
}

class _CycleTrackingPageState extends State<CycleTrackingPage> {
  late DateTime _selectedDay;
  late DateTime _focusedDay;
  final DateTime _today = DateTime.now();

  String nextCyclePrediction = '';
  String lastPeriod = '';
  String cycleLength = '';

  List<Map<String, String>> videoSuggestions = [
    {
      'title': 'Top 5 Menstrual Health Tips',
      'thumbnail': 'https://img.youtube.com/vi/fmH7mz8eK7I/hqdefault.jpg',
      'url': 'https://www.youtube.com/watch?v=fmH7mz8eK7I',
    },
    {
      'title': 'How to Reduce Cramps Naturally',
      'thumbnail': 'https://img.youtube.com/vi/spe_mto4gFk/hqdefault.jpg',
      'url': 'https://www.youtube.com/watch?v=spe_mto4gFk',
    },
    {
      'title': 'Yoga Poses for Menstrual Pain',
      'thumbnail': 'https://img.youtube.com/vi/zcvo9VLVHWc/hqdefault.jpg',
      'url': 'https://www.youtube.com/watch?v=zcvo9VLVHWc',
    },
    {
      'title': 'Foods to Eat During Your Period',
      'thumbnail': 'https://img.youtube.com/vi/fmH7mz8eK7I/hqdefault.jpg',
      'url': 'https://www.youtube.com/watch?v=fmH7mz8eK7I',
    },
    {
      'title': 'Understanding Your Menstrual Cycle',
      'thumbnail': 'https://img.youtube.com/vi/spe_mto4gFk/hqdefault.jpg',
      'url': 'https://www.youtube.com/watch?v=spe_mto4gFk',
    },
  ];

  List<Map<String, String>> news = [
    {
      'title': 'Breakthrough in Menstrual Pain Research',
      'description':
          'A new study reveals promising treatments for reducing cramps.',
    },
    {
      'title': 'Menstrual Products and Sustainability',
      'description': 'Exploring eco-friendly menstrual products.',
    },
    {
      'title': 'Diet and Menstrual Health',
      'description': 'The impact of diet on your menstrual cycle.',
    },
    {
      'title': 'The Importance of Tracking Your Period',
      'description':
          'Tracking your period can reveal important health insights.',
    },
    {
      'title': 'Innovations in Menstrual Technology',
      'description': 'The latest tech designed to support menstrual health.',
    },
  ];

  List<Map<String, String>> dataLogs = [
    {'id': '1', 'title': 'Mood', 'value': 'Happy'},
    {'id': '1', 'title': 'Energy Level', 'value': 'High'},
    {'id': '8', 'title': 'Mood', 'value': 'Tired'},
    {'id': '8', 'title': 'Energy Level', 'value': 'Moderate'},
    {'id': '10', 'title': 'Mood', 'value': 'Irritated'},
    {'id': '10', 'title': 'Energy Level', 'value': 'Low'},
    {'id': '12', 'title': 'Mood', 'value': 'Relaxed'},
    {'id': '12', 'title': 'Energy Level', 'value': 'High'},
  ];

  @override
  void initState() {
    super.initState();
    _selectedDay = _today;
    _focusedDay = _today;
    fetchData();
    fetchPrediction();
  }

  Future<void> fetchData() async {
    try {
      final response =
          await http.get(Uri.parse('http://127.0.0.1:5000/api/data'));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          nextCyclePrediction = data['nextCyclePrediction'] ?? 'N/A';
          lastPeriod = data['lastPeriod'] ?? 'N/A';
          cycleLength = data['cycleLength'] ?? 'N/A';
        });
      } else {
        print('Failed to fetch data: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching data: $e');
    }
  }

  Future<int?> getUserId() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getInt('user_id');
  }

  Future<void> fetchPrediction() async {
    try {
      int? userId = await getUserId();
      final response = await http.post(
        Uri.parse('http://127.0.0.1:5000/predict_cycle'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'id': userId}),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          nextCyclePrediction = data['predictedStartDate'].toString() ?? 'N/A';
          lastPeriod = data['predictedEndDate'].toString() ?? 'N/A';
          cycleLength = data['predictedCycleLength'].toString() ?? 'N/A';
        });
      } else {
        print('Failed to fetch prediction: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching prediction: $e');
    }
  }

  void _launchURL(String urlString) async {
    final Uri url = Uri.parse(urlString);
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      print('Could not launch $urlString');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cycle Tracking'),
        backgroundColor: Colors.pink,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Track Your Menstrual Cycle',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              Text('Next Cycle Prediction: $nextCyclePrediction',
                  style: const TextStyle(fontSize: 14)),
              const SizedBox(height: 10),
              Text('Last Period: $lastPeriod',
                  style: const TextStyle(fontSize: 14)),
              const SizedBox(height: 10),
              Text('Cycle Length: $cycleLength',
                  style: const TextStyle(fontSize: 14)),
              const SizedBox(height: 30),
              TableCalendar<DateTime>(
                firstDay: DateTime.utc(2020, 1, 1),
                lastDay: DateTime.utc(2030, 12, 31),
                focusedDay: _focusedDay,
                selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                onDaySelected: (selectedDay, focusedDay) {
                  setState(() {
                    _selectedDay = selectedDay;
                    _focusedDay = focusedDay;
                  });
                },
              ),
              const SizedBox(height: 30),
              const Text('Video Suggestions',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              CarouselSlider(
                options: CarouselOptions(
                  height: 200,
                  autoPlay: true,
                  enlargeCenterPage: true,
                  viewportFraction: 0.8,
                  autoPlayInterval: Duration(seconds: 3),
                ),
                items: videoSuggestions.map((item) {
                  return Builder(
                    builder: (BuildContext context) {
                      return GestureDetector(
                        onTap: () => _launchURL(item['url']!),
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 5),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: const [
                              BoxShadow(
                                color: Colors.black26,
                                blurRadius: 5,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.network(
                                  item['thumbnail']!,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              Positioned(
                                bottom: 10,
                                left: 10,
                                right: 10,
                                child: Container(
                                  color: Colors.black54,
                                  padding: const EdgeInsets.all(5),
                                  child: Text(
                                    item['title']!,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 30),
              const Text('Latest News',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              news.isEmpty
                  ? const Text("No news available.")
                  : Column(
                      children: news
                          .map((item) => Card(
                                margin: const EdgeInsets.only(bottom: 10),
                                child: ListTile(
                                  title: Text(item['title']!),
                                  subtitle: Text(item['description']!),
                                ),
                              ))
                          .toList(),
                    ),
              const SizedBox(height: 30),
              const Text('Your Data Logs',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              dataLogs.isEmpty
                  ? const Text("No data logs found.")
                  : Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Table(
                              border: TableBorder.all(),
                              children: [
                                TableRow(
                                  decoration: BoxDecoration(
                                    color: Colors.grey[200],
                                  ),
                                  children: const [
                                    TableCell(
                                      child: Padding(
                                        padding: EdgeInsets.all(8.0),
                                        child: Text(
                                          'ID',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ),
                                    TableCell(
                                      child: Padding(
                                        padding: EdgeInsets.all(8.0),
                                        child: Text(
                                          'Title',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ),
                                    TableCell(
                                      child: Padding(
                                        padding: EdgeInsets.all(8.0),
                                        child: Text(
                                          'Value',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                ...dataLogs.map((item) {
                                  return TableRow(
                                    children: [
                                      TableCell(
                                        child: Padding(
                                          padding: const EdgeInsets.all(8.0),
                                          child: Text(item['id']!),
                                        ),
                                      ),
                                      TableCell(
                                        child: Padding(
                                          padding: const EdgeInsets.all(8.0),
                                          child: Text(item['title']!),
                                        ),
                                      ),
                                      TableCell(
                                        child: Padding(
                                          padding: const EdgeInsets.all(8.0),
                                          child: Text(item['value']!),
                                        ),
                                      ),
                                    ],
                                  );
                                }),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
