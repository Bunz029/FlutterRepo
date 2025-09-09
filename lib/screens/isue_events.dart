import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class IsueEventsPage extends StatefulWidget {
  @override
  _IsueEventsPageState createState() => _IsueEventsPageState();
}

class _IsueEventsPageState extends State<IsueEventsPage> {
  List<dynamic> events = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchEvents();
  }

  // Fetch events from your API
  Future<void> _fetchEvents() async {
    try {
      final response = await http.get(Uri.parse('http://10.0.2.2:8000/api/events'));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          events = data; // Store events in the events list
          isLoading = false;
        });
      } else {
        setState(() {
          isLoading = false;
        });
        _showErrorDialog('Failed to load events');
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      _showErrorDialog('An error occurred: $e');
    }
  }

  // Show error dialog
  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Events')),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: events.length,
              itemBuilder: (context, index) {
                final event = events[index];
                
                // Using null-aware operators and providing default values
                final imageUrl = event['image_url'] ?? 'https://via.placeholder.com/150'; // Default image
                final eventName = event['event_name'] ?? 'No Event Name';
                final description = event['description'] ?? 'No Description Available';
                final eventDate = event['event_date'] ?? 'No Date Available';

                return Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Card(
                    elevation: 4.0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      children: [
                        // Image banner at the top
                        Image.network(
                          imageUrl,
                          width: double.infinity,
                          height: 200, // Set the height for the image
                          fit: BoxFit.cover,
                        ),
                        // Event details
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Event name
                              Text(
                                eventName,
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              // Event description
                              Text(
                                description,
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.black54,
                                ),
                              ),
                              const SizedBox(height: 16),
                              // Event date
                              Text(
                                'Date: $eventDate',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
