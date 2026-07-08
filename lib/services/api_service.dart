import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/wallpaper_model.dart';

class ApiService {
  static const String apiKey = "SEbm6tS5yx5oAZ7O7kkH097BW12brrAGDGDLdbCYJM3DPW4AfBHwNZKH";

  Future<List<Wallpaper>> searchWallpaper(String query) async {
    final response = await http.get(
      Uri.parse(
        'https://api.pexels.com/v1/search?query=$query&per_page=30',
      ),
      headers: {
        'Authorization': apiKey,
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      List photos = data['photos'];

      return photos
          .map((e) => Wallpaper.fromJson(e))
          .toList();
    }

    return [];
  }
}