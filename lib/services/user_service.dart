import 'dart:convert';
import 'package:http/http.dart' as http;

class UserService {
  final String baseUrl = 'https://10.0.2.2:8000/api'; // Base URL for your backend

  // Fetch user information based on userId (for /me endpoint)
  Future<Map<String, dynamic>> getUserInfo({required int id}) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/students/$id'), // Fetch information based on userId
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer YOUR_AUTH_TOKEN', // Replace with actual token
        },
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);  // Return the user's data
      } else {
        throw Exception('Failed to load user info: ${response.body}');
      }
    } catch (e) {
      throw Exception('Error fetching user info: $e');
    }
  }

  // Update personal information for the logged-in student
  Future<Map<String, dynamic>> updatePersonalInfo({
    required int id,
    required String name,
    required String email,
    String? oldPassword,
    String? newPassword,
    String? confirmPassword,
  }) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/students/me'), // Targeting the logged-in student's info
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer YOUR_AUTH_TOKEN', // Replace with actual token
        },
        body: jsonEncode({
          'name': name,
          'email': email,
          'old_password': oldPassword,
          'new_password': newPassword,
          'confirm_password': confirmPassword,
        }),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body); // Return updated student data
      } else {
        throw Exception('Failed to update student info: ${response.body}');
      }
    } catch (e) {
      throw Exception('Error updating student info: $e');
    }
  }
}
