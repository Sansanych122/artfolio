import 'package:cloud_firestore/cloud_firestore.dart';

class Artwork {
  final String id;
  final String title;
  final String author;
  final String description;
  final String imageUrl;
  final List<String> tags;
  final String date;
  final String userId; // НОВЕ ПОЛЕ

  Artwork({
    required this.id,
    required this.title,
    required this.author,
    required this.description,
    required this.imageUrl,
    required this.tags,
    required this.date,
    required this.userId, // Додаємо в конструктор
  });

  factory Artwork.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Artwork(
      id: doc.id,
      title: data['title'] ?? '',
      author: data['author'] ?? 'Невідомий',
      description: data['description'] ?? '',
      imageUrl: data['imageUrl'] ?? '',
      tags: List<String>.from(data['tags'] ?? []),
      date: data['date'] ?? '',
      userId: data['userId'] ?? '', // Зчитуємо ID користувача
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'author': author,
      'description': description,
      'imageUrl': imageUrl,
      'tags': tags,
      'date': date,
      'userId': userId, // Зберігаємо ID
    };
  }
}