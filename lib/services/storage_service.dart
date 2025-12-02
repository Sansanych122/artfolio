import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as path;

class StorageService {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<String> uploadImage(XFile imageFile) async {
    try {
      print('Початок завантаження файлу: ${imageFile.name}'); // DEBUG log

      final Uint8List fileBytes = await imageFile.readAsBytes();
      print('Розмір файлу: ${fileBytes.lengthInBytes} байт'); // DEBUG log

      final fileName = '${DateTime.now().millisecondsSinceEpoch}${path.extension(imageFile.path)}';
      final String pathName = 'uploads/$fileName';

      // Використовуємо uploadBinary
      print('Відправка запиту до Supabase...'); // DEBUG log

      await _supabase.storage.from('artworks').uploadBinary(
        pathName,
        fileBytes,
        fileOptions: const FileOptions(
          cacheControl: '3600',
          upsert: false,
        ),
      );

      print('Завантаження успішне. Отримання URL...'); // DEBUG log
      final String publicUrl = _supabase.storage.from('artworks').getPublicUrl(pathName);

      print('URL отримано: $publicUrl'); // DEBUG log
      return publicUrl;

    } on StorageException catch (e) {
      // Специфічна помилка Supabase Storage
      print('!!! ПОМИЛКА SUPABASE STORAGE !!!');
      print('Message: ${e.message}');
      print('StatusCode: ${e.statusCode}');
      print('Error: ${e.error}');
      throw Exception('Supabase Storage Error: ${e.message}');
    } catch (e) {
      // Загальна помилка
      print('!!! НЕВІДОМА ПОМИЛКА !!!: $e');
      throw Exception('Помилка завантаження зображення: $e');
    }
  }
}