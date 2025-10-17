import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  _ProfilePageState createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _heightController = TextEditingController();
  final TextEditingController _cycleLengthController = TextEditingController();

  DateTime _lastPeriodDate = DateTime.now();
  final List<DateTime?> _selectedStartDates = List.filled(6, null);
  final List<DateTime?> _selectedEndDates = List.filled(6, null);
  final List<Map<String, dynamic>> _cycleHistory = [];
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  void _selectLastPeriodDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _lastPeriodDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _lastPeriodDate = picked;
      });
    }
  }

  void _selectStartDate(int index) async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedStartDates[index] ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _selectedStartDates[index] = picked;
        _selectedEndDates[index] = null;
      });
    }
  }

  void _selectEndDate(int index) async {
    if (_selectedStartDates[index] == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select start date first")),
      );
      return;
    }
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedEndDates[index] ?? _selectedStartDates[index]!,
      firstDate: _selectedStartDates[index]!,
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _selectedEndDates[index] = picked;
      });
    }
  }

  Future<int?> getUserId() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getInt('user_id');
  }

  void _saveProfileData() async {
    int? userId = await getUserId();
    _cycleHistory.clear();
    for (int i = 0; i < 6; i++) {
      if (_selectedStartDates[i] != null && _selectedEndDates[i] != null) {
        _cycleHistory.add({
          'month': i + 1,
          'start_date': _selectedStartDates[i]!.toIso8601String(),
          'end_date': _selectedEndDates[i]!.toIso8601String(),
          'duration':
              _selectedEndDates[i]!.difference(_selectedStartDates[i]!).inDays,
        });
      }
    }

    final url = Uri.parse('http://127.0.0.1:5000/saveProfile');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'user_id': userId,
        'name': _nameController.text,
        'age': _ageController.text,
        'weight': _weightController.text,
        'height': _heightController.text,
        'cycleLength': _cycleLengthController.text,
        'lastPeriodDate': _lastPeriodDate.toIso8601String(),
        'cycleHistory': _cycleHistory,
      }),
    );

    if (response.statusCode == 200) {
      _showDialog('Success', 'Profile data saved successfully!');
    } else {
      _showDialog('Error', 'Failed to save profile data!');
    }
  }

  void _showDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:
          AppBar(title: const Text('Profile'), backgroundColor: Colors.pink),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(labelText: 'Name')),
                TextFormField(
                    controller: _ageController,
                    decoration: const InputDecoration(labelText: 'Age'),
                    keyboardType: TextInputType.number),
                TextFormField(
                    controller: _weightController,
                    decoration: const InputDecoration(labelText: 'Weight (kg)'),
                    keyboardType: TextInputType.number),
                TextFormField(
                    controller: _heightController,
                    decoration: const InputDecoration(labelText: 'Height (cm)'),
                    keyboardType: TextInputType.number),
                TextFormField(
                    controller: _cycleLengthController,
                    decoration:
                        const InputDecoration(labelText: 'Cycle Length (days)'),
                    keyboardType: TextInputType.number),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Last Period Date:'),
                    TextButton(
                      onPressed: _selectLastPeriodDate,
                      child: Text(_lastPeriodDate.toString().split(' ')[0]),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const Text('Enter your last 6 months menstruation cycle data:',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                for (int i = 0; i < 6; i++)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Month ${i + 1}:',
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      Row(
                        children: [
                          IconButton(
                              icon: const Icon(Icons.calendar_today),
                              onPressed: () => _selectStartDate(i)),
                          Text(_selectedStartDates[i] != null
                              ? _selectedStartDates[i]!.toString().split(' ')[0]
                              : 'Not Selected'),
                        ],
                      ),
                      Row(
                        children: [
                          IconButton(
                              icon: const Icon(Icons.calendar_today),
                              onPressed: () => _selectEndDate(i)),
                          Text(_selectedEndDates[i] != null
                              ? _selectedEndDates[i]!.toString().split(' ')[0]
                              : 'Not Selected'),
                        ],
                      ),
                    ],
                  ),
                const SizedBox(height: 20),
                ElevatedButton(
                    onPressed: _saveProfileData, child: const Text('Submit')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
