import 'package:art_gallery/models/artwork.dart';
import 'package:art_gallery/services/storage_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart'; // Додано
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

enum GalleryStatus { initial, loading, success, error }

class GalleryNotifier extends ChangeNotifier {
  GalleryStatus _status = GalleryStatus.initial;
  List<Artwork> _artworks = [];
  String? _errorMessage;
  String _searchQuery = '';

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final StorageService _storageService = StorageService();
  final FirebaseAuth _auth = FirebaseAuth.instance; // Для отримання поточного юзера

  GalleryStatus get status => _status;
  String? get errorMessage => _errorMessage;

  List<Artwork> get filteredArtworks {
    if (_searchQuery.isEmpty) {
      return _artworks;
    } else {
      final query = _searchQuery.toLowerCase();
      return _artworks.where((art) {
        final titleMatch = art.title.toLowerCase().contains(query);
        final tagMatch = art.tags.any((tag) => tag.toLowerCase().contains(query));
        return titleMatch || tagMatch;
      }).toList();
    }
  }

  Future<void> fetchArtworks() async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        _artworks = [];
        notifyListeners();
        return;
      }

      _status = GalleryStatus.loading;
      notifyListeners();

      // ФІЛЬТРАЦІЯ: беремо тільки записи поточного користувача
      final snapshot = await _firestore
          .collection('artworks')
          .where('userId', isEqualTo: user.uid)
          .orderBy('date', descending: true)
          .get();

      _artworks = snapshot.docs.map((doc) => Artwork.fromFirestore(doc)).toList();

      _status = GalleryStatus.success;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _status = GalleryStatus.error;
      notifyListeners();
    }
  }

  Future<void> addArtwork(Artwork artwork, XFile? imageFile) async {
    try {
      final user = _auth.currentUser;
      if (user == null) throw Exception('Користувач не авторизований');

      _status = GalleryStatus.loading;
      notifyListeners();

      String imageUrl = artwork.imageUrl;

      if (imageFile != null) {
        imageUrl = await _storageService.uploadImage(imageFile);
      }

      final newArtworkData = {
        'title': artwork.title,
        'author': artwork.author,
        'description': artwork.description,
        'imageUrl': imageUrl,
        'tags': artwork.tags,
        'date': artwork.date,
        'userId': user.uid, // ЗБЕРІГАЄМО UID
      };

      await _firestore.collection('artworks').add(newArtworkData);
      await fetchArtworks();

    } catch (e) {
      _errorMessage = e.toString();
      _status = GalleryStatus.error;
      notifyListeners();
    }
  }

  Future<void> editArtwork(Artwork artwork, XFile? newImageFile) async {
    try {
      // Зберігаємо старий userId, щоб не загубити прив'язку
      final user = _auth.currentUser;
      if (user == null) throw Exception('Користувач не авторизований');

      _status = GalleryStatus.loading;
      notifyListeners();

      String imageUrl = artwork.imageUrl;

      if (newImageFile != null) {
        imageUrl = await _storageService.uploadImage(newImageFile);
      }

      final updatedData = {
        'title': artwork.title,
        'author': artwork.author,
        'description': artwork.description,
        'imageUrl': imageUrl,
        'tags': artwork.tags,
        'date': artwork.date,
        'userId': user.uid, // Оновлюємо або зберігаємо поточного власника
      };

      await _firestore.collection('artworks').doc(artwork.id).update(updatedData);
      await fetchArtworks();

    } catch (e) {
      _errorMessage = e.toString();
      _status = GalleryStatus.error;
      notifyListeners();
    }
  }

  // НОВИЙ МЕТОД: Видалення
  Future<void> deleteArtwork(String artworkId) async {
    try {
      _status = GalleryStatus.loading;
      notifyListeners();

      await _firestore.collection('artworks').doc(artworkId).delete();

      await fetchArtworks(); // Оновлюємо список
    } catch (e) {
      _errorMessage = e.toString();
      _status = GalleryStatus.error;
      notifyListeners();
    }
  }

  void updateSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }
}