import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/photo_model.dart';

class PhotoService {
  static Future<List<PhotoModel>> getPhotos() async {
    final response = await http.get(
      Uri.parse('https://picsum.photos/v2/list?page=2&limit=10'),
    );

    if (response.statusCode == 200) {
      List data = jsonDecode(response.body);
      // Ambil hanya 10 gambar pertama
      List only10Photos = data.take(10).toList();
      return only10Photos.map((e) => PhotoModel.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load photos');
    }
  }
}
