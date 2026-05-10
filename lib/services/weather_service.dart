import 'dart:convert';
import 'package:http/http.dart' as http;

class WeatherResult {
  final String city;
  final String emoji;
  final String message;

  WeatherResult({required this.city, required this.emoji, required this.message});
}

class WeatherService {
  final String apiKey = '4e3c7628923f48c28e6135623251107';

  Future<WeatherResult> fetchWeather(double lat, double lon) async {
    final url = Uri.parse(
        'https://api.weatherapi.com/v1/current.json?key=$apiKey&q=$lat,$lon');

    final response = await http.get(url);
    if (response.statusCode != 200) {
      throw Exception('Weather API failed');
    }

    final data = json.decode(response.body);
    final condition = data['current']['condition']['text'] ?? '';
    final city = data['location']['name'] ?? '';
    final cloud = data['current']['cloud'] ?? 0;
    final precip = data['current']['precip_mm'] ?? 0.0;
    final wind = data['current']['wind_kph'] ?? 0.0;
    final isDay = data['current']['is_day'] == 1;
    final temp = data['current']['temp_c'] ?? 0;

    String emoji = '🌤️';
    String message = 'Mild day ahead.';

    if (!isDay) {
      emoji = '🌙';
      message = 'Night hours. Grid dependency expected.';
    } else if (condition.contains("Thunder")) {
      emoji = '⚡';
      message = 'Storm risk — avoid high loads today.';
    } else if (condition.contains("Rain") || precip > 0.5) {
      emoji = '🌧️';
      message = 'Rain expected. Consider grid prioritization.';
    } else if (condition.contains("Sunny") && cloud < 20) {
      emoji = '☀️';
      message = 'Perfect solar day! Expect high generation.';
    } else if (condition.contains("Overcast") || cloud > 80) {
      emoji = '🌫️';
      message = 'Low sunlight. Solar output will drop.';
    } else if (condition.contains("Partly") || (cloud >= 20 && cloud <= 60)) {
      emoji = '🌤️';
      message = 'Partly cloudy. Slight solar impact.';
    } else if (wind > 35) {
      emoji = '🌪️';
      message = 'High wind. Safety check recommended.';
    } else if (temp > 38) {
      emoji = '🔥';
      message = 'High temp. Expect extra fan/AC usage.';
    }

    return WeatherResult(city: city, emoji: emoji, message: message);
  }

  Future<String> fetchTomorrowForecast(double lat, double lon) async {
    final url = Uri.parse('https://api.weatherapi.com/v1/forecast.json?key=$apiKey&q=$lat,$lon&days=2');

    final response = await http.get(url);
    if (response.statusCode != 200) {
      throw Exception('Failed to load forecast');
    }

    final jsonData = jsonDecode(response.body);
    final forecast = jsonData['forecast']['forecastday'][1]['day'];
    final condition = forecast['condition']['text'].toString().toLowerCase();

    if (condition.contains('rain') || condition.contains('storm')) {
      return '🌧️ Rain or storm expected. Expect low solar efficiency.';
    } else if (condition.contains('cloud')) {
      return '⛅ Cloudy skies expected. Moderate solar performance.';
    } else {
      return '☀️ Clear skies ahead. Great solar generation expected!';
    }
  }
}
