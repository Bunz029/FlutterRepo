import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/room.dart';

class MapService {
  // Configuration for different environments
  static const bool useEmulator = false; // Set to true for emulator, false for real device
  static const String computerIP = '10.34.212.42'; // Computer's IP address
  
  final String baseUrl = useEmulator 
      ? 'http://10.0.2.2:8000/api' 
      : 'http://$computerIP:8000/api';
  final String storageUrl = useEmulator 
      ? 'http://10.0.2.2:8000/storage' 
      : 'http://$computerIP:8000/storage';

  // Fetch active map
  Future<Map<String, dynamic>> getActiveMap() async {
    try {
      // Fetch only published maps and find the active one
      // This prevents unpublished changes from appearing in the app
      final response = await http.get(
        Uri.parse('$baseUrl/published/maps'),
        headers: {
          'Cache-Control': 'no-cache',
          'Pragma': 'no-cache',
        },
      );
      print('Map API Response Status: ${response.statusCode}');
      print('Map API Response Body: ${response.body}');

      if (response.statusCode == 200) {
        List<dynamic> maps = json.decode(response.body);
        print('Found ${maps.length} maps');
        
        if (maps.isEmpty) {
          throw Exception('No maps found in the system');
        }
        
        // Find the active map
        final activeMap = maps.firstWhere(
          (map) => map['is_active'] == true,
          orElse: () => throw Exception('No active map found'),
        );
        
        print('Active map found: ${activeMap['name']}, image: ${activeMap['image_path']}');
        print('Map dimensions: ${activeMap['width']} x ${activeMap['height']}');
        
        // Resolve and verify a working image URL from possible formats
        if (activeMap['image_path'] != null && activeMap['image_path'].toString().isNotEmpty) {
          final resolved = await _resolveBestImageUrl(activeMap['image_path'].toString());
          activeMap['image_url'] = resolved;
        } else {
          print('Warning: Active map has no image path');
        }
        
        return activeMap;
      } else {
        throw Exception('Failed to load maps: ${response.statusCode}');
      }
    } catch (e) {
      print('Error in getActiveMap: $e');
      rethrow;
    }
  }

  // Try multiple candidates and return the first that responds with 200
  Future<String> _resolveBestImageUrl(String rawPath) async {
    final List<String> candidates = [];

    // Absolute URL from backend
    if (rawPath.startsWith('http://') || rawPath.startsWith('https://')) {
      try {
        final uri = Uri.parse(rawPath);
        final host = (uri.host == 'localhost' || uri.host == '127.0.0.1') ? (useEmulator ? '10.0.2.2' : computerIP) : uri.host;
        candidates.add(uri.replace(host: host, port: 8000).toString());
      } catch (_) {
        // fallthrough to relative handling
      }
    }

    // Relative path handling
    String clean = rawPath.startsWith('/') ? rawPath.substring(1) : rawPath;

    final hostUrl = useEmulator ? 'http://10.0.2.2:8000' : 'http://$computerIP:8000';
    
    if (clean.startsWith('storage/')) {
      candidates.add('$hostUrl/$clean');
      final withoutStorage = clean.substring('storage/'.length);
      candidates.add('$hostUrl/storage/$withoutStorage');
    } else {
      // e.g., maps/..., images/buildings/...
      candidates.add('$hostUrl/storage/$clean');
    }

    // As a last resort, try Laravel public path variant (rare, but seen in misconfigured setups)
    candidates.add('$hostUrl/storage/app/public/$clean');

    for (final url in candidates) {
      try {
        final head = await http.head(Uri.parse(url));
        print('Testing image candidate => $url [${head.statusCode}]');
        if (head.statusCode == 200) return url;
      } catch (e) {
        print('Candidate failed: $url ($e)');
      }
    }

    // Fallback to first candidate or placeholder
    if (candidates.isNotEmpty) return candidates.first;
    return 'https://via.placeholder.com/1200x800?text=Map+Image+Not+Found';
  }
  
  // Get all published buildings for a specific map
  Future<List<dynamic>> getBuildingsForMap(int mapId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/published/buildings'),
        headers: {
          'Cache-Control': 'no-cache',
          'Pragma': 'no-cache',
        },
      );
      print('Buildings API Response Status: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final List<dynamic> allBuildings = json.decode(response.body);
        print('Found ${allBuildings.length} total buildings');
        
        // Filter published buildings for the specific map
        final mapBuildings = allBuildings.where((building) => building['map_id'] == mapId).toList();
        print('Found ${mapBuildings.length} published buildings for map ID $mapId');
        
                 // Add full image URLs to each building
         for (var building in mapBuildings) {
           if (building['image_path'] != null && building['image_path'].toString().isNotEmpty) {
             building['image_url'] = '$storageUrl/${building['image_path']}';
           }
           print('Building: ${building['building_name']} at (${building['x_coordinate']}, ${building['y_coordinate']}) size: ${building['width']}x${building['height']} for map ID $mapId');
           print('  Building data fields: ${building.keys.toList()}');
         }
        
        return mapBuildings;
      } else {
        throw Exception('Failed to load buildings: ${response.statusCode}');
      }
    } catch (e) {
      print('Error in getBuildingsForMap: $e');
      rethrow;
    }
  }
  
  // Get a specific building by ID
  Future<Map<String, dynamic>> getBuilding(int buildingId) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/published/buildings/$buildingId'));
      
      if (response.statusCode == 200) {
        final building = json.decode(response.body);
        
        // Add the full image URL
        if (building['image_path'] != null && building['image_path'].toString().isNotEmpty) {
          building['image_url'] = '$storageUrl/${building['image_path']}';
        }
        
        return building;
      } else {
        throw Exception('Failed to load building: ${response.statusCode}');
      }
    } catch (e) {
      print('Error in getBuilding: $e');
      rethrow;
    }
  }
  
  // Helper method to get the full image URL
  String getImageUrl(String? imagePath) {
    if (imagePath == null || imagePath.isEmpty) {
      return 'https://via.placeholder.com/200x200?text=No+Image';
    }

    // If backend already returned a full URL, rewrite host for emulator if needed
    if (imagePath.startsWith('http://') || imagePath.startsWith('https://')) {
      try {
        final uri = Uri.parse(imagePath);
        final host = uri.host;
        // Replace localhost-like hosts with appropriate IP
        if (host == 'localhost' || host == '127.0.0.1') {
          final targetHost = useEmulator ? '10.0.2.2' : computerIP;
          final rewritten = uri.replace(host: targetHost, port: 8000).toString();
          print('Rewrote absolute image URL: $rewritten');
          return rewritten;
        }
        return imagePath;
      } catch (_) {
        // Fall through to relative handling
      }
    }

    // Relative path handling
    String cleanPath = imagePath.startsWith('/') ? imagePath.substring(1) : imagePath;

    // If path already begins with 'storage/', prefix with host only to avoid double 'storage'
    if (cleanPath.startsWith('storage/')) {
      final hostUrl = useEmulator ? 'http://10.0.2.2:8000' : 'http://$computerIP:8000';
      final fullUrl = '$hostUrl/$cleanPath';
      print('Generated image URL (storage-prefixed): $fullUrl from path: $imagePath');
      return fullUrl;
    }

  final fullUrl = '$storageUrl/$cleanPath';
  print('Generated image URL: $fullUrl from path: $imagePath');
  return fullUrl;
}

// Room-related methods
  
  // Get all rooms for a specific building
  Future<List<Room>> getRoomsForBuilding(int buildingId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/buildings/$buildingId/rooms'),
        headers: {
          'Cache-Control': 'no-cache',
          'Pragma': 'no-cache',
        },
      );
      
      print('Rooms API Response Status: ${response.statusCode}');
      print('Rooms API Response Body: ${response.body}');
      
      if (response.statusCode == 200) {
        final List<dynamic> roomsJson = json.decode(response.body);
        print('Found ${roomsJson.length} rooms for building ID $buildingId');
        
        final rooms = roomsJson.map((roomJson) => Room.fromJson(roomJson)).toList();
        
        // Log room details for debugging
        for (var room in rooms) {
          print('Room: ${room.name}, ID: ${room.id}, Panorama: ${room.panoramaImagePath}');
        }
        
        return rooms;
      } else if (response.statusCode == 404) {
        print('No rooms found for building ID $buildingId');
        return [];
      } else {
        throw Exception('Failed to load rooms: ${response.statusCode}');
      }
    } catch (e) {
      print('Error in getRoomsForBuilding: $e');
      // Return sample data for now if API fails
      return _getSampleRooms(buildingId);
    }
  }
  
  // Get a specific room by ID
  Future<Room?> getRoom(int roomId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/rooms/$roomId'),
        headers: {
          'Cache-Control': 'no-cache',
          'Pragma': 'no-cache',
        },
      );
      
      if (response.statusCode == 200) {
        final roomJson = json.decode(response.body);
        return Room.fromJson(roomJson);
      } else if (response.statusCode == 404) {
        return null;
      } else {
        throw Exception('Failed to load room: ${response.statusCode}');
      }
    } catch (e) {
      print('Error in getRoom: $e');
      return null;
    }
  }
  
  // Sample rooms data for testing (will be replaced by API data)
  List<Room> _getSampleRooms(int buildingId) {
    return [
      Room(
        id: 1,
        name: 'Computer Lab 1',
        description: 'Main computer laboratory with 30 workstations and modern equipment for programming and software development',
        buildingId: buildingId,
        panoramaImagePath: null, // Using sample panorama in viewer
        thumbnailPath: null,
      ),
      Room(
        id: 2,
        name: 'Conference Room',
        description: 'Modern conference room with video conferencing capabilities and interactive whiteboard',
        buildingId: buildingId,
        panoramaImagePath: null,
        thumbnailPath: null,
      ),
      Room(
        id: 3,
        name: 'Library Study Hall',
        description: 'Quiet study area with individual workstations and extensive digital resources',
        buildingId: buildingId,
        panoramaImagePath: null,
        thumbnailPath: null,
      ),
      Room(
        id: 4,
        name: 'Science Laboratory',
        description: 'Fully equipped chemistry and physics laboratory with safety equipment and modern instruments',
        buildingId: buildingId,
        panoramaImagePath: null,
        thumbnailPath: null,
      ),
      Room(
        id: 5,
        name: 'Auditorium',
        description: 'Large auditorium with seating for 200 people, perfect for presentations and events',
        buildingId: buildingId,
        panoramaImagePath: null,
        thumbnailPath: null,
      ),
      Room(
        id: 6,
        name: 'Faculty Office',
        description: 'Private office space for faculty members with comfortable seating and work area',
        buildingId: buildingId,
        panoramaImagePath: null,
        thumbnailPath: null,
      ),
    ];
  }
}