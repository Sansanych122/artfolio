import 'package:art_gallery/models/artwork.dart';
import 'package:art_gallery/notifiers/gallery_notifier.dart';
import 'package:art_gallery/widgets/art_dialogs.dart';
import 'package:art_gallery/widgets/artwork_item.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class GalleryPage extends StatefulWidget {
  final Future<void> Function() onLogout;
  const GalleryPage({super.key, required this.onLogout});

  @override
  State<GalleryPage> createState() => _GalleryPageState();
}

class _GalleryPageState extends State<GalleryPage> {
  final TextEditingController _searchController = TextEditingController();
  final User? currentUser = FirebaseAuth.instance.currentUser;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      context.read<GalleryNotifier>().updateSearchQuery(_searchController.text);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // --- ЛОГІКА ДІАЛОГІВ ---

  void _openDetailView(Artwork artwork) {
    // Зберігаємо notifier до відкриття діалогу
    final galleryNotifier = context.read<GalleryNotifier>();

    showDialog(
      context: context,
      builder: (context) => ArtDetailView(
        artwork: artwork,
        onEdit: (art) {
          Navigator.of(context).pop();
          _openEditForm(art);
        },
        onDelete: (id) async {
          final confirm = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: Text('Видалити роботу?'),
              content: Text('Цю дію неможливо скасувати.'),
              actions: [
                TextButton(
                    child: Text('Ні'),
                    onPressed: () => Navigator.pop(ctx, false)),
                TextButton(
                    child: Text('Так', style: TextStyle(color: Colors.red)),
                    onPressed: () => Navigator.pop(ctx, true)),
              ],
            ),
          );

          if (confirm == true) {
            if (mounted) Navigator.of(context).pop(); // Закриваємо деталі
            await galleryNotifier.deleteArtwork(id); // Видаляємо
          }
        },
      ),
    );
  }

  void _openEditForm(Artwork artwork) {
    final galleryNotifier = context.read<GalleryNotifier>();

    showDialog(
      context: context,
      builder: (context) => ChangeNotifierProvider.value(
        value: galleryNotifier,
        child: ArtFormDialog(
          artwork: artwork,
        ),
      ),
    );
  }

  void _openAddForm() {
    final galleryNotifier = context.read<GalleryNotifier>();

    showDialog(
      context: context,
      builder: (context) => ChangeNotifierProvider.value(
        value: galleryNotifier,
        child: ArtFormDialog(),
      ),
    );
  }

  // --- ІНТЕРФЕЙС ---

  @override
  Widget build(BuildContext context) {
    final String displayName = currentUser?.displayName != null &&
        currentUser!.displayName!.isNotEmpty
        ? currentUser!.displayName!
        : (currentUser?.email ?? 'Користувач');

    return Scaffold(
      appBar: AppBar(
        title: Text('ArtFolio',
            style: TextStyle(
                color: Theme.of(context).primaryColor,
                fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white.withOpacity(0.95),
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.black.withOpacity(0.1),
        elevation: 2,
        actions: [
          // Ім'я користувача
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Row(
              children: [
                Icon(Icons.person, color: Colors.grey[700], size: 20),
                SizedBox(width: 8),
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: 120),
                  child: Text(
                    displayName,
                    style: TextStyle(
                        color: Colors.black87, fontWeight: FontWeight.w600),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),

          // Пошук (тільки для широких екранів)
          if (MediaQuery.of(context).size.width > 700) ...[
            SizedBox(width: 16),
            Container(
              width: 200,
              height: 40,
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Пошук...',
                  prefixIcon: Icon(Icons.search, size: 20),
                  contentPadding:
                  EdgeInsets.symmetric(vertical: 0, horizontal: 10),
                  filled: true,
                  fillColor: Colors.grey[100],
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: BorderSide.none),
                ),
              ),
            ),
          ],

          SizedBox(width: 8),
          IconButton(
            icon: Icon(Icons.add_circle_outline,
                color: Theme.of(context).primaryColor),
            tooltip: 'Додати роботу',
            onPressed: _openAddForm,
          ),
          IconButton(
            icon: Icon(Icons.logout, color: Colors.red[400]),
            tooltip: 'Вийти',
            onPressed: widget.onLogout,
          ),
          SizedBox(width: 8),
        ],
      ),
      body: Consumer<GalleryNotifier>(
        builder: (context, notifier, child) {
          if (notifier.status == GalleryStatus.loading) {
            return Center(child: CircularProgressIndicator());
          }

          if (notifier.status == GalleryStatus.error) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 60, color: Colors.red),
                  SizedBox(height: 16),
                  Text('Не вдалося завантажити дані',
                      style: Theme.of(context).textTheme.headlineSmall),
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text(notifier.errorMessage ?? 'Невідома помилка',
                        textAlign: TextAlign.center),
                  ),
                  SizedBox(height: 20),
                  FilledButton(
                    onPressed: () => notifier.fetchArtworks(),
                    child: Text('Спробувати ще'),
                  )
                ],
              ),
            );
          }

          if (notifier.filteredArtworks.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.art_track, size: 60, color: Colors.grey[300]),
                  SizedBox(height: 16),
                  Text('Галерея порожня',
                      style: Theme.of(context).textTheme.headlineSmall),
                  SizedBox(height: 8),
                  Text('Додайте свою першу роботу!',
                      style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
            );
          }

          // АДАПТИВНА СІТКА (GRID)
          return LayoutBuilder(
            builder: (context, constraints) {
              // За замовчуванням 2 колонки (для мобільних)
              int crossAxisCount = 2;
              // Співвідношення сторін: ширина / висота.
              // 0.75 робить картки вищими (гарно для вертикальних фото + текст)
              double childAspectRatio = 0.75;

              if (constraints.maxWidth > 1200) {
                crossAxisCount = 4;
                childAspectRatio = 0.85;
              } else if (constraints.maxWidth > 900) {
                crossAxisCount = 3;
                childAspectRatio = 0.8;
              }
              // Для ширини < 900 (включаючи телефони) залишається 2 колонки

              return GridView.builder(
                padding: EdgeInsets.all(12), // Менший відступ для економії місця
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: childAspectRatio,
                ),
                itemCount: notifier.filteredArtworks.length,
                itemBuilder: (context, index) {
                  final artwork = notifier.filteredArtworks[index];
                  return ArtworkItem(
                    artwork: artwork,
                    onClick: () => _openDetailView(artwork),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}