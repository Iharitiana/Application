class Post {
  final int id;
  final String text;
  final List<String> images;
  final String date;
  final String adminName;

  Post({required this.id, required this.text, required this.images, required this.date, required this.adminName});

  factory Post.fromJson(Map<String, dynamic> json) => Post(
    id: json['id'],
    text: json['text'],
    images: List<String>.from(json['images']),
    date: json['date'],
    adminName: json['admin_name'],
  );
}