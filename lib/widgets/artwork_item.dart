import 'package:flutter/material.dart';
import 'package:art_gallery/models/artwork.dart';

class ArtworkItem extends StatelessWidget {
  final Artwork artwork;
  final VoidCallback onClick;

  const ArtworkItem({
    super.key,
    required this.artwork,
    required this.onClick,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onClick,
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 4,
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Зображення
            Image.network(
              artwork.imageUrl,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return Center(
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    value: loadingProgress.expectedTotalBytes != null
                        ? loadingProgress.cumulativeBytesLoaded /
                        loadingProgress.expectedTotalBytes!
                        : null,
                  ),
                );
              },
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: Colors.grey[200],
                  child: Icon(Icons.broken_image, color: Colors.grey),
                );
              },
            ),

            // Градієнт для читабельності тексту
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.black.withOpacity(0.8), Colors.transparent],
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  stops: [0.0, 0.6],
                ),
              ),
            ),

            // Текстова інформація
            Positioned(
              bottom: 12,
              left: 12,
              right: 12,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    artwork.title,
                    maxLines: 1, // Обмеження в 1 рядок
                    overflow: TextOverflow.ellipsis, // Три крапки якщо не влазить
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16, // Зменшений шрифт для мобільних
                      fontWeight: FontWeight.bold,
                      shadows: [Shadow(blurRadius: 2, color: Colors.black)],
                    ),
                  ),
                  SizedBox(height: 2),
                  if (artwork.tags.isNotEmpty)
                    Text(
                      artwork.tags[0],
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 12,
                        shadows: [Shadow(blurRadius: 2, color: Colors.black)],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}