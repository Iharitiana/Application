import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/post.dart';
import '../providers/auth_provider.dart';
import '../providers/post_provider.dart';

class PostCard extends StatelessWidget {
  final Post post;
  final bool isAdmin;
  final VoidCallback? onRefresh;

  PostCard({required this.post, required this.isAdmin, this.onRefresh});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.all(12),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(post.adminName, style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 4),
            Text(post.date, style: TextStyle(color: Colors.grey)),
            SizedBox(height: 8),
            Text(post.text),
            SizedBox(height: 8),
            Wrap(
              children: post.images.map((imgUrl) => Image.network(
                imgUrl,
                width: 120,
                height: 120,
                fit: BoxFit.cover,
              )).toList(),
            ),
            if (isAdmin)
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  IconButton(icon: Icon(Icons.edit), onPressed: () {/* TODO: Modifier */}),
                  IconButton(
                    icon: Icon(Icons.delete),
                    onPressed: () async {
                      final postProvider = Provider.of<PostProvider>(context, listen: false);
                      final authProvider = Provider.of<AuthProvider>(context, listen: false);
                      bool ok = await postProvider.deletePost(post.id, authProvider.token);
                      if (!ok) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Erreur lors de la suppression')),
                        );
                      } else {
                        onRefresh?.call();
                      }
                    },
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}