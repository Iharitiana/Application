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

  void _showEditDialog(BuildContext context) {
    final textController = TextEditingController(text: post.text);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Modifier la publication'),
        content: TextField(
          controller: textController,
          maxLines: 3,
          decoration: InputDecoration(labelText: 'Texte'),
        ),
        actions: [
          TextButton(
            child: Text('Annuler'),
            onPressed: () => Navigator.pop(ctx),
          ),
          ElevatedButton(
            child: Text('Valider'),
            onPressed: () async {
              final postProvider = Provider.of<PostProvider>(context, listen: false);
              final authProvider = Provider.of<AuthProvider>(context, listen: false);
              bool ok = await postProvider.updatePost(post.id, textController.text, authProvider.token);
              Navigator.pop(ctx);
              if (!ok) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Erreur lors de la modification')),
                );
              } else {
                onRefresh?.call();
              }
            },
          ),
        ],
      ),
    );
  }

  void _showImage(BuildContext context, String imgUrl) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        child: InteractiveViewer(
          child: Image.network(imgUrl),
        ),
      ),
    );
  }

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
              spacing: 8,
              runSpacing: 8,
              children: post.images.map((imgUrl) => GestureDetector(
                onTap: () => _showImage(context, imgUrl),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    imgUrl,
                    width: 100,
                    height: 100,
                    fit: BoxFit.cover,
                  ),
                ),
              )).toList(),
            ),
            if (isAdmin)
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  IconButton(
                    icon: Icon(Icons.edit),
                    onPressed: () => _showEditDialog(context),
                  ),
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