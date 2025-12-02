import 'dart:io';
import 'package:art_gallery/models/artwork.dart';
import 'package:art_gallery/notifiers/gallery_notifier.dart';
import 'package:flutter/foundation.dart'; // Для kIsWeb
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

class _BaseArtDialog extends StatelessWidget {
  final Widget child;
  final double maxWidth;

  const _BaseArtDialog({
    required this.child,
    this.maxWidth = 672,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 10,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Stack(
          children: [
            SingleChildScrollView(child: child),
            Positioned(
              top: 8,
              right: 8,
              child: IconButton(
                icon: Icon(Icons.close),
                onPressed: () => Navigator.of(context).pop(),
                splashRadius: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ArtDetailView extends StatelessWidget {
  final Artwork artwork;
  final Function(Artwork) onEdit;
  final Function(String) onDelete;

  const ArtDetailView({
    super.key,
    required this.artwork,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return _BaseArtDialog(
      maxWidth: 900,
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Wrap(
          spacing: 32,
          runSpacing: 32,
          alignment: WrapAlignment.center,
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 400),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  artwork.imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (ctx, _, __) => Container(
                    height: 200,
                    color: Colors.grey[200],
                    child: Icon(Icons.broken_image, size: 50),
                  ),
                ),
              ),
            ),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 400),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(artwork.title,
                      style: Theme.of(context).textTheme.headlineLarge),
                  SizedBox(height: 4),
                  Text(
                    '${artwork.author} - ${artwork.date}',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(color: Colors.grey[600]),
                  ),
                  SizedBox(height: 24),
                  Text(artwork.description,
                      style: Theme.of(context).textTheme.bodyLarge),
                  SizedBox(height: 24),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: artwork.tags
                        .map((tag) => Chip(
                      label: Text(tag),
                      backgroundColor: Theme.of(context)
                          .primaryColor
                          .withOpacity(0.1),
                      labelStyle: TextStyle(
                          color: Theme.of(context).primaryColor),
                      side: BorderSide.none,
                    ))
                        .toList(),
                  ),
                  SizedBox(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton.icon(
                        icon: Icon(Icons.delete_outline, color: Colors.red),
                        label: Text('Видалити',
                            style: TextStyle(color: Colors.red)),
                        onPressed: () => onDelete(artwork.id),
                      ),
                      SizedBox(width: 16),
                      OutlinedButton(
                        child: Text('Редагувати'),
                        onPressed: () => onEdit(artwork),
                      ),
                    ],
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

class ArtFormDialog extends StatefulWidget {
  final Artwork? artwork;

  const ArtFormDialog({
    super.key,
    this.artwork,
  });

  @override
  State<ArtFormDialog> createState() => _ArtFormDialogState();
}

class _ArtFormDialogState extends State<ArtFormDialog> {
  late TextEditingController _titleController;
  late TextEditingController _descController;
  late TextEditingController _tagsController;

  XFile? _pickedImage;
  String? _currentImageUrl;
  final ImagePicker _picker = ImagePicker();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _titleController =
        TextEditingController(text: widget.artwork?.title ?? '');
    _descController =
        TextEditingController(text: widget.artwork?.description ?? '');
    _tagsController =
        TextEditingController(text: widget.artwork?.tags.join(', ') ?? '');
    _currentImageUrl = widget.artwork?.imageUrl;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _tagsController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final XFile? pickedFile =
    await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _pickedImage = pickedFile;
      });
    }
  }

  Future<void> _handleSubmit() async {
    setState(() => _isLoading = true);

    final notifier = context.read<GalleryNotifier>();

    final artworkToSave = Artwork(
      id: widget.artwork?.id ?? '',
      title: _titleController.text,
      description: _descController.text,
      tags: _tagsController.text
          .split(',')
          .map((t) => t.trim())
          .where((t) => t.isNotEmpty)
          .toList(),
      imageUrl: _currentImageUrl ?? '',
      author: widget.artwork?.author ?? 'Мій акаунт',
      date: widget.artwork?.date ??
          DateTime.now().toIso8601String().split('T')[0],
      userId: widget.artwork?.userId ?? '',
    );

    try {
      if (widget.artwork != null) {
        await notifier.editArtwork(artworkToSave, _pickedImage);
      } else {
        await notifier.addArtwork(artworkToSave, _pickedImage);
      }
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Помилка: $e')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.artwork != null;

    return _BaseArtDialog(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: 16),
            Text(
              isEditing ? 'Редагувати роботу' : 'Додати нову роботу',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            SizedBox(height: 24),
            GestureDetector(
              onTap: _pickImage,
              child: Container(
                height: 200,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade400),
                ),
                child: _pickedImage != null
                    ? ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: kIsWeb
                      ? Image.network(_pickedImage!.path,
                      fit: BoxFit.cover)
                      : Image.file(File(_pickedImage!.path),
                      fit: BoxFit.cover),
                )
                    : (_currentImageUrl != null &&
                    _currentImageUrl!.isNotEmpty)
                    ? ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(_currentImageUrl!,
                      fit: BoxFit.cover),
                )
                    : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add_a_photo,
                        size: 40, color: Colors.grey),
                    SizedBox(height: 8),
                    Text('Натисніть, щоб обрати фото',
                        style: TextStyle(color: Colors.grey[600])),
                  ],
                ),
              ),
            ),
            SizedBox(height: 16),
            TextFormField(
              controller: _titleController,
              decoration: InputDecoration(labelText: 'Назва'),
            ),
            SizedBox(height: 16),
            TextFormField(
              controller: _descController,
              decoration: InputDecoration(labelText: 'Опис'),
              maxLines: 4,
            ),
            SizedBox(height: 16),
            TextFormField(
              controller: _tagsController,
              decoration: InputDecoration(labelText: 'Теги (через кому)'),
            ),
            SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton(
                  child: Text('Скасувати'),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                SizedBox(width: 16),
                FilledButton(
                  child: _isLoading
                      ? SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2))
                      : Text('Зберегти'),
                  onPressed: _isLoading ? null : _handleSubmit,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}