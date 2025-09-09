import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class EmotionalLogPage extends StatefulWidget {
  @override
  _EmotionalLogPageState createState() => _EmotionalLogPageState();
}

class _EmotionalLogPageState extends State<EmotionalLogPage> {
  String? _selectedEmotion;
  TextEditingController _noteController = TextEditingController();

  // Map emotions to their corresponding IDs
  final Map<String, int> emotionMap = {
    "Happy": 1,
    "Sad": 2,
    "Stressed": 3,
    "Excited": 4,
    "Tired": 5,
    "Neutral": 6
  };

 Future<void> submitEmotion() async {
  // Get the stored authentication token
  final prefs = await SharedPreferences.getInstance();
  final token = prefs.getString('auth_token');

  if (token == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Authentication required")),
    );
    return;
  }

  // Validate emotion selection
  if (_selectedEmotion == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Please select an emotion")),
    );
    return;
  }

  final String url = 'http://10.0.2.2:8000/api/test-store-emotional-log';

  try {
    final response = await http.post(
      Uri.parse(url),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: json.encode({
        'emotion_id': emotionMap[_selectedEmotion], // Ensure this is an integer
        'notes': _noteController.text,
      }),
    );

    // Print out full response details for debugging
    print('Response Status Code: ${response.statusCode}');
    print('Response Body: ${response.body}');

    final responseBody = json.decode(response.body);

    if (response.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(responseBody['message'] ?? "Emotion logged successfully!")),
      );
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            responseBody['message'] ?? 
            "Error logging emotion. Status code: ${response.statusCode}"
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  } catch (e) {
    print('Error submitting emotion: $e');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Network error: $e"),
        backgroundColor: Colors.red,
      ),
    );
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Log Your Emotion"),
        centerTitle: true,
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              "How are you feeling today?",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 20),
            DropdownButtonFormField<String>(
              value: _selectedEmotion,
              decoration: InputDecoration(
                labelText: "Select your emotion",
                border: OutlineInputBorder(),
              ),
              hint: Text("Choose an emotion"),
              onChanged: (String? newValue) {
                setState(() {
                  _selectedEmotion = newValue;
                });
              },
              items: emotionMap.keys.map<DropdownMenuItem<String>>((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value),
                );
              }).toList(),
              validator: (value) => value == null ? 'Please select an emotion' : null,
            ),
            SizedBox(height: 20),
            TextField(
              controller: _noteController,
              decoration: InputDecoration(
                labelText: "Notes (optional)",
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: submitEmotion,
              child: Text("Submit Emotion"),
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: 15),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    // Clean up the controller when the widget is disposed
    _noteController.dispose();
    super.dispose();
  }
}