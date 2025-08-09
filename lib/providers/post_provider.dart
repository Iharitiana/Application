import 'package:flutter/material.dart';
import '../models/post.dart';
import '../services/api_service.dart';

class PostProvider extends ChangeNotifier {
  List<Post> posts = [];

  Future<void> fetchPosts(String token) async {
    posts = (await ApiService.getPosts(token)).map<Post>((json) => Post.fromJson(json)).toList();
    notifyListeners();
  }

  Future<bool> addPost(String text, List<List<int>> images, String token) async {
    return await ApiService.addPost(text, images, token);
  }

  Future<bool> deletePost(int postId, String token) async {
    bool success = await ApiService.deletePost(postId, token);
    if (success) {
      posts.removeWhere((p) => p.id == postId);
      notifyListeners();
    }
    return success;
  }
}