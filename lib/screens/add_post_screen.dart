import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/post_provider.dart';

class AddPostScreen extends StatefulWidget {
  @override
  State<AddPostScreen> createState() => _AddPostScreenState();
}

class _AddPostScreenState extends State<AddPostScreen> {
  final _formKey = GlobalKey<FormState>();
  String text = '';
  List<XFile> images = [];
  bool isLoading = false;

  Future<void> pickImages() async {
    final picker = ImagePicker();
    final picked = await picker.pickMultiImage();
    setState(() => images = picked);
  }

  Future<List<List<int>>> compressImages(List<XFile> files) async {
    List<List<int>> compressed = [];
    for (var file in files) {
      var result = await FlutterImageCompress.compressWithFile(
        file.path,
        minWidth: 800,
        minHeight: 600,
        quality: 70,
      );
      if (result != null) compressed.add(result);
    }
    return compressed;
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final postProvider = Provider.of<PostProvider>(context);

    return Scaffold(
      appBar: AppBar(title: Text('Nouvelle publication')),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                decoration: InputDecoration(labelText: 'Texte'),
                maxLines: 3,
                validator: (val) => val!.isNotEmpty ? null : 'Champ requis',
                onChanged: (val) => text = val,
              ),
              SizedBox(height: 16),
              ElevatedButton.icon(
                icon: Icon(Icons.image),
                label: Text('Ajouter des images'),
                onPressed: pickImages,
              ),
              SizedBox(height: 8),
              Wrap(
                children: images.map((img) => Image.file(
                  File(img.path),
                  width: 80,
                  height: 80,
                  fit: BoxFit.cover,
                )).toList(),
              ),
              SizedBox(height: 24),
              isLoading
                  ? CircularProgressIndicator()
                  : ElevatedButton(
                onPressed: () async {
                  if (_formKey.currentState!.validate()) {
                    setState(() => isLoading = true);
                    var compressed = await compressImages(images);
                    bool success = await postProvider.addPost(
                      text, compressed, authProvider.token,
                    );
                    setState(() => isLoading = false);
                    if (success) Navigator.pop(context);
                    else ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Erreur lors de la publication')),
                    );
                  }
                },
                child: Text('Publier'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}