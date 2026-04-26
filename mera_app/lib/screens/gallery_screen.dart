import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../main.dart';
import '../providers/store.dart';
import '../models/models.dart';
import '../widgets/common.dart';
import 'package:uuid/uuid.dart';

class GalleryScreen extends StatefulWidget {
  const GalleryScreen({super.key});

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  List<Photo> _photos = [];
  final _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() => setState(() => _photos = Store.getPhotos());

  Future<void> _pickImages() async {
    final picked = await _picker.pickMultiImage(imageQuality: 85);
    if (picked.isEmpty) return;
    for (final x in picked) {
      _photos.add(Photo(id: const Uuid().v4(), path: x.path, name: x.name, addedAt: DateTime.now().millisecondsSinceEpoch));
    }
    await Store.savePhotos(_photos);
    _load();
    if (mounted) showToast(context, '${picked.length} photo add ho gayi! 🖼️');
  }

  Future<void> _pickCamera() async {
    final x = await _picker.pickImage(source: ImageSource.camera, imageQuality: 85);
    if (x == null) return;
    _photos.add(Photo(id: const Uuid().v4(), path: x.path, name: x.name, addedAt: DateTime.now().millisecondsSinceEpoch));
    await Store.savePhotos(_photos);
    _load();
    if (mounted) showToast(context, 'Photo add ho gayi! 📷');
  }

  void _viewPhoto(int index) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => _PhotoViewer(
      photos: _photos, initialIndex: index,
      onDelete: (id) async {
        _photos.removeWhere((p) => p.id == id);
        await Store.savePhotos(_photos);
        _load();
      },
    )));
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Row(children: [
              const Text('🖼️ Gallery', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
              const Spacer(),
              GestureDetector(
                onTap: _pickCamera,
                child: Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(50), border: Border.all(color: AppColors.border)),
                  child: const Row(children: [Icon(Icons.camera_alt_outlined, size: 16, color: AppColors.accent), SizedBox(width: 6), Text('Camera', style: TextStyle(fontSize: 12))])),
              ),
            ]),
          ),

          // Upload zone
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: GestureDetector(
              onTap: _pickImages,
              child: Container(
                width: double.infinity, padding: const EdgeInsets.symmetric(vertical: 24),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.accent.withOpacity(0.3), width: 2),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Column(children: [
                  Text('📷', style: TextStyle(fontSize: 32)),
                  SizedBox(height: 8),
                  Text('Photos Upload Karo', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                  SizedBox(height: 4),
                  Text('Tap karke select karo', style: TextStyle(fontSize: 12, color: AppColors.muted)),
                ]),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Grid
          Expanded(
            child: _photos.isEmpty
              ? const EmptyState(emoji: '🖼️', text: 'Koi photo nahi', sub: 'Upar se add karo')
              : GridView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3, crossAxisSpacing: 3, mainAxisSpacing: 3,
                  ),
                  itemCount: _photos.length,
                  itemBuilder: (_, i) {
                    final p = _photos[i];
                    return GestureDetector(
                      onTap: () => _viewPhoto(i),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: Image.file(File(p.path), fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(color: AppColors.card,
                            child: const Icon(Icons.broken_image, color: AppColors.muted))),
                      ),
                    );
                  },
                ),
          ),
        ]),
      ),
    );
  }
}

// ── Photo Viewer ──────────────────────────────────────────────────────────────
class _PhotoViewer extends StatefulWidget {
  final List<Photo> photos;
  final int initialIndex;
  final Function(String id) onDelete;

  const _PhotoViewer({required this.photos, required this.initialIndex, required this.onDelete});

  @override
  State<_PhotoViewer> createState() => _PhotoViewerState();
}

class _PhotoViewerState extends State<_PhotoViewer> {
  late int _index;
  late PageController _pageCtrl;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex;
    _pageCtrl = PageController(initialPage: _index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(children: [
        PageView.builder(
          controller: _pageCtrl,
          itemCount: widget.photos.length,
          onPageChanged: (i) => setState(() => _index = i),
          itemBuilder: (_, i) => InteractiveViewer(
            child: Image.file(File(widget.photos[i].path), fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => const Center(child: Icon(Icons.broken_image, color: Colors.white54, size: 64))),
          ),
        ),
        // Top bar
        Positioned(top: 0, left: 0, right: 0, child: SafeArea(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
              colors: [Colors.black87, Colors.transparent])),
            child: Row(children: [
              GestureDetector(onTap: () => Navigator.pop(context),
                child: Container(width: 36, height: 36, decoration: BoxDecoration(color: Colors.white12, shape: BoxShape.circle),
                  child: const Icon(Icons.close, color: Colors.white, size: 20))),
              const Spacer(),
              Text('${_index + 1} / ${widget.photos.length}', style: const TextStyle(color: Colors.white70, fontSize: 13)),
            ]),
          ),
        )),
        // Bottom bar
        Positioned(bottom: 0, left: 0, right: 0, child: SafeArea(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.bottomCenter, end: Alignment.topCenter,
              colors: [Colors.black87, Colors.transparent])),
            child: Row(children: [
              Expanded(child: OutlinedButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back, size: 16),
                label: const Text('Wapas'),
                style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: Colors.white24)),
              )),
              const SizedBox(width: 12),
              Expanded(child: ElevatedButton.icon(
                onPressed: () async {
                  final id = widget.photos[_index].id;
                  if (widget.photos.length == 1) { Navigator.pop(context); }
                  else { setState(() { widget.photos.removeAt(_index); if (_index >= widget.photos.length) { _index--; _pageCtrl.jumpToPage(_index); } }); }
                  widget.onDelete(id);
                },
                icon: const Icon(Icons.delete_outline, size: 16),
                label: const Text('Delete'),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade900, foregroundColor: Colors.white),
              )),
            ]),
          ),
        )),
      ]),
    );
  }
}
