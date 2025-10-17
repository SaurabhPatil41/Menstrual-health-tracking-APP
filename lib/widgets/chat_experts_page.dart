import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';

class ChatExpertsPage extends StatefulWidget {
  const ChatExpertsPage({super.key});

  @override
  State<ChatExpertsPage> createState() => _ChatExpertsPageState();
}

class _ChatExpertsPageState extends State<ChatExpertsPage> {
  final TextEditingController _searchController = TextEditingController();

  final List<Map<String, dynamic>> allDoctors = [
    {
      'name': 'Dr. Priya Sharma',
      'specialty': 'Gynecologist',
      'contact': '9876543210',
      'location': LatLng(19.0760, 72.8777),
      'rating': 4.5,
    },
    {
      'name': 'Dr. Aman Verma',
      'specialty': 'Endocrinologist',
      'contact': '9123456789',
      'location': LatLng(19.2183, 72.9781),
      'rating': 4.2,
    },
    {
      'name': 'Dr. Neha Patil',
      'specialty': 'Nutritionist',
      'contact': '9988776655',
      'location': LatLng(19.0330, 73.0297),
      'rating': 4.8,
    },
    {
      'name': 'Dr. Kavita Rao',
      'specialty': 'Gynecologist',
      'contact': '9876541230',
      'location': LatLng(19.095, 72.861),
      'rating': 4.3,
    },
    {
      'name': 'Dr. Ramesh Kulkarni',
      'specialty': 'Dermatologist',
      'contact': '9765432109',
      'location': LatLng(19.200, 72.850),
      'rating': 4.0,
    },
  ];

  List<Map<String, dynamic>> filteredDoctors = [];

  @override
  void initState() {
    super.initState();
    filteredDoctors = allDoctors;
  }

  void _filterDoctors(String query) {
    setState(() {
      filteredDoctors = allDoctors.where((doctor) {
        final name = doctor['name'].toString().toLowerCase();
        final specialty = doctor['specialty'].toString().toLowerCase();
        return name.contains(query.toLowerCase()) ||
            specialty.contains(query.toLowerCase());
      }).toList();
    });

    if (filteredDoctors.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sorry, no matching doctors found')),
      );
    }
  }

  void _bookAppointment(BuildContext context, String doctorName) async {
    DateTime? selectedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Colors.pink,
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );

    if (selectedDate == null) return;

    TimeOfDay? selectedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Colors.pink,
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );

    if (selectedTime == null) return;

    final DateTime finalDateTime = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
      selectedTime.hour,
      selectedTime.minute,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Appointment booked with $doctorName on ${finalDateTime.toLocal()}',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chat with Experts'),
        backgroundColor: Colors.pink,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Chat with Experts',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search by name or specialty',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onChanged: _filterDoctors,
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.pink,
                padding:
                    const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text('Start General Chat'),
            ),
            const SizedBox(height: 20),
            const Text(
              'Available Doctors:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            ...filteredDoctors.map((doctor) {
              return Card(
                elevation: 2,
                margin: const EdgeInsets.symmetric(vertical: 8),
                child: ListTile(
                  title: Text(doctor['name'] as String),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Specialty: ${doctor['specialty']}'),
                      Text('Contact: ${doctor['contact']}'),
                      RatingBarIndicator(
                        rating: (doctor['rating'] as num).toDouble(),
                        itemBuilder: (context, _) => const Icon(
                          Icons.star,
                          color: Colors.amber,
                        ),
                        itemCount: 5,
                        itemSize: 20.0,
                        direction: Axis.horizontal,
                      ),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.chat, color: Colors.pink),
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                                content: Text('Chat with ${doctor['name']}')),
                          );
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.calendar_today,
                            color: Colors.pink),
                        onPressed: () {
                          _bookAppointment(context, doctor['name']);
                        },
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
            const SizedBox(height: 10),
            const Text(
              'Find Nearest Doctor:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Container(
              height: 300,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: FlutterMap(
                  options: MapOptions(
                    center: LatLng(19.0760, 72.8777),
                    zoom: 10.5,
                    interactiveFlags: InteractiveFlag.all,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.example.app',
                    ),
                    MarkerLayer(
                      markers: allDoctors.map((doctor) {
                        return Marker(
                          width: 80.0,
                          height: 80.0,
                          point: doctor['location'] as LatLng,
                          child: Tooltip(
                            message: doctor['name'] as String,
                            child: const Icon(
                              Icons.location_pin,
                              color: Colors.red,
                              size: 40,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
