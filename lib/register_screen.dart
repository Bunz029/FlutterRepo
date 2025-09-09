import 'package:http/http.dart' as http;
import 'dart:convert';

Future<void> registerUser(String email, String password, String role) async {
    final response = await http.post(
      Uri.parse('http://10.0.2.2:8000/register'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode(<String, String>{
        'email': email,
        'password': password,
        'role': role,
      }),
    );

    if (response.statusCode == 201) {
      print('User registered successfully');
    } else {
      print('Failed to register: ${response.body}');
    }
}

Future<void> loginUser(String email, String password) async {
    final response = await http.post(
      Uri.parse('http://10.0.2.2:8000/login'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode(<String, String>{
        'email': email,
        'password': password,
      }),
    );

    if (response.statusCode == 200) {
      print('Login successful: ${response.body}');
    } else {
      print('Failed to login: ${response.body}');
    }
}
