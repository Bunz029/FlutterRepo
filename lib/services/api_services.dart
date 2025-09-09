import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  // Production Railway API URL
  final String baseUrl = 'https://laravelrepo-production.up.railway.app/api';
  
  // For local development, uncomment one of these:
  // final String baseUrl = 'http://10.0.2.2:8000/api'; // Emulator
  // final String baseUrl = 'http://192.168.1.X:8000/api'; // Real device

  // Fetch active map
  Future<Map<String, dynamic>> fetchActiveMap() async {
    final response = await http.get(Uri.parse('$baseUrl/map/active'));

    if (response.statusCode == 200) {
      Map<String, dynamic> map = json.decode(response.body);
      
      // Add the full image URL
      if (map['image_path'] != null) {
        map['image_url'] = 'https://laravelrepo-production.up.railway.app/storage/${map['image_path']}';
      }
      
      return map;
    } else {
      throw Exception('Failed to load active map');
    }
  }

  // Fetch all buildings
  Future<List<dynamic>> fetchBuildings(int mapId) async {
    final response = await http.get(Uri.parse('$baseUrl/buildings'));

    if (response.statusCode == 200) {
      List<dynamic> allBuildings = json.decode(response.body);
      
      // Filter buildings for the specified map
      List<dynamic> filteredBuildings = allBuildings
          .where((building) => building['map_id'] == mapId)
          .toList();
      
      // Add image URLs to each building
      for (var building in filteredBuildings) {
        if (building['image_path'] != null) {
          building['image_url'] = 'https://laravelrepo-production.up.railway.app/storage/${building['image_path']}';
        }
      }
      
      return filteredBuildings;
    } else {
      throw Exception('Failed to load buildings');
    }
  }

  // Fetch a single building by its ID
  Future<Map<String, dynamic>> fetchBuildingInfo(int buildingId) async {
    final response = await http.get(Uri.parse('$baseUrl/buildings/$buildingId'));

    if (response.statusCode == 200) {
      Map<String, dynamic> building = json.decode(response.body);
      
      // Add the full image URL
      if (building['image_path'] != null) {
        building['image_url'] = 'https://laravelrepo-production.up.railway.app/storage/${building['image_path']}';
      }
      
      return building;
    } else {
      throw Exception('Failed to load building info');
    }
  }

  // Fetch data for faculty
  Future<List<dynamic>> fetchFaculty() async {
    final response = await http.get(Uri.parse('$baseUrl/faculty'));

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to load faculty');
    }
  }

  // Fetch data for events
  Future<List<dynamic>> fetchEvents() async {
    final response = await http.get(Uri.parse('$baseUrl/events'));

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to load events');
    }
  }

  // Helper method to get image URL
  String? getImageUrl(String? imagePath) {
    if (imagePath == null || imagePath.isEmpty) {
      return null;
    }
    return 'https://laravelrepo-production.up.railway.app/storage/$imagePath';
  }
}

