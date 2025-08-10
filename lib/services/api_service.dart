import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'http://192.168.88.11:5000'; // Pour l'émulateur Android

  static Future<Map<String, dynamic>> login(String email, String password) async {
    var res = await http.post(
      Uri.parse('$baseUrl/login'),
      body: {'email': email, 'password': password},
    );
    return json.decode(res.body);
  }

  static Future<Map<String, dynamic>> register(String nom, String prenom, String email, String password, String type) async {
    var res = await http.post(
      Uri.parse('$baseUrl/register'),
      body: {'nom': nom, 'prenom': prenom, 'email': email, 'password': password, 'type': type},
    );
    return json.decode(res.body);
  }

  static Future<List<dynamic>> getPosts(String token) async {
    var res = await http.get(
      Uri.parse('$baseUrl/posts'),
      headers: {'Authorization': 'Bearer $token'},
    );
    return json.decode(res.body)['posts'];
  }

  static Future<bool> addPost(String text, List<List<int>> images, String token) async {
    var request = http.MultipartRequest('POST', Uri.parse('$baseUrl/posts'));
    request.headers['Authorization'] = 'Bearer $token';
    request.fields['text'] = text;
    for (int i = 0; i < images.length; i++) {
      request.files.add(http.MultipartFile.fromBytes('images', images[i], filename: 'image$i.jpg'));
    }
    var res = await request.send();
    return res.statusCode == 200;
  }

  static Future<bool> deletePost(int postId, String token) async {
    var res = await http.delete(
      Uri.parse('$baseUrl/posts/$postId'),
      headers: {'Authorization': 'Bearer $token'},
    );
    return json.decode(res.body)['success'] == true;
  }

  static Future<bool> updatePost(int postId, String text, String token) async {
    var res = await http.patch(
      Uri.parse('$baseUrl/posts/$postId'),
      headers: {'Authorization': 'Bearer $token'},
      body: {'text': text},
    );
    return json.decode(res.body)['success'] == true;
  }
}