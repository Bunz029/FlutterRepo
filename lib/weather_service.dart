import 'dart:convert';
import 'package:http/http.dart' as http;

class WeatherService {
  final String apiKey = 'b28c1acc65e14866bb4162235240612'; // Replace with your OpenWeatherMap API key
  final String cityName = 'Echague';   // Replace with your university's location

  // Method name changed from getWeather to fetchWeather
  Future<Map<String, dynamic>> fetchWeather() async {
    final String url = 'http://api.weatherapi.com/v1/current.json?key=$apiKey&q=$cityName&aqi=no';
 // 'metric' for Celsius

    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        return json.decode(response.body); // Return the weather data as a map
      } else {
        throw Exception('Failed to load weather data: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to fetch weather: $e');
    }
  }
}
