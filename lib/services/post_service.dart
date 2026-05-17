import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/post_model.dart';

class PostService {
  // membuat static metode

  static Future<List<PostModel>> getPosts() async {
    //inisialisasi variabel
    final response = await http.get(
      Uri.parse('https://jsonplaceholder.typicode.com/posts'),
    );

    //pengkondisian if jika berhasil
    if (response.statusCode == 200) {
      //decode dari data agar terbaca oleh dart
      List data = jsonDecode(response.body);
      List only10Post = data.take(10).toList();
      //mapping
      return only10Post.map((e) => PostModel.fromJson(e)).toList();
    }
    //perkondisian jika gagal
    else {
      throw Exception('Failed to load data');
    }
  }
}
