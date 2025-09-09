import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class AuthScreen extends StatefulWidget {
  @override
  _AuthScreenState createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool isLogin = true;
  bool isLoading = false;  // Add a loading state

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController nameController = TextEditingController();

  void toggleAuthMode() {
    setState(() {
      isLogin = !isLogin;
    });
  }

 void login(BuildContext context) async {
  final response = await http.post(
    Uri.parse('http://10.0.2.2:8000/api/login/student'),
    headers: {'Content-Type': 'application/json'},
    body: json.encode({
      'email': emailController.text,
      'password': passwordController.text,
    }),
  );

  if (response.statusCode == 200) {
    final data = json.decode(response.body);
    final token = data['token']; // Assume the token is in the 'token' field of the response
    print('Login successful: ${data['message']}');

    // Save the token in SharedPreferences
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);

    // Verify that the token is saved correctly
    String? savedToken = prefs.getString('auth_token');
    print('Token saved: $savedToken'); // This will print the token to the log

    // Navigate to the campus map page
    Navigator.pushReplacementNamed(context, '/campusMap');
  } else {
    final data = json.decode(response.body);
    _showErrorDialog(context, data['message']);
  }
}

  void register(BuildContext context) async {
    setState(() {
      isLoading = true;  // Start loading
    });

    final response = await http.post(
      Uri.parse('http://10.0.2.2:8000/api/register/student'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'name': nameController.text,
        'email': emailController.text,
        'password': passwordController.text,
        'password_confirmation': passwordController.text, // Include this
      }),
    );

    setState(() {
      isLoading = false;  // Stop loading after response
    });

    if (response.statusCode == 201) {
      final data = json.decode(response.body);
      print('Registration successful: ${data['message']}');
      setState(() {
        isLogin = true;
      });
    } else {
      final data = json.decode(response.body);
      _showErrorDialog(context, data['message']);
    }
  }

  void _showErrorDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isLogin ? 'Login Failed' : 'Registration Failed'),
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
      appBar: AppBar(title: Text(isLogin ? 'Login' : 'Register')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                isLogin ? 'WELCOME BACK' : 'CREATE ACCOUNT',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
              const SizedBox(height: 40),
              if (!isLogin)
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(
                    labelText: 'Name',
                    border: OutlineInputBorder(),
                  ),
                ),
              if (!isLogin) const SizedBox(height: 20),
              TextField(
                controller: emailController,
                decoration: InputDecoration(
                  labelText: 'Email Address',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'Password',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              isLoading
                  ? CircularProgressIndicator()  // Show loading spinner if loading
                  : ElevatedButton(
                      onPressed: () => isLogin ? login(context) : register(context),
                      child: Text(isLogin ? 'Login' : 'Register'),
                    ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: toggleAuthMode,
                child: Text(isLogin
                    ? "Don't have an account? Register"
                    : 'Already have an account? Login'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
