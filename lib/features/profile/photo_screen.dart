import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../core/storage/photo_store.dart';

class PhotoScreen extends StatefulWidget {
  const PhotoScreen({super.key, required this.photoKey, required this.title});
  final String photoKey;
  final String title;

  @override
  State<PhotoScreen> createState() => _PhotoScreenState();
}

class _PhotoScreenState extends State<PhotoScreen> {
  late final _store = PhotoStore(widget.photoKey);
  final _picker = ImagePicker();
  Uint8List? _image;
  bool _busy = true;

  @override
  void initState() {
    super.initState();
    unawaited(_restore());
  }

  Future<void> _restore() async {
    try {
      final data = await _store.read();
      if (mounted) _image = data;
    } on Exception {
      _message('Could not restore the photo.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _message(String text) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
    }
  }

  Future<bool> _cameraAllowed() async {
    final status = await Permission.camera.request();
    if (!mounted) return false;
    switch (status) {
      case PermissionStatus.granted:
        return true;
      case PermissionStatus.permanentlyDenied:
        final open = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Camera access is blocked'),
            content: const Text(
              'Allow camera access in Settings, or choose an existing photo.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Open settings'),
              ),
            ],
          ),
        );
        if (open == true && !await openAppSettings()) {
          _message('Could not open settings.');
        }
        return false;
      case PermissionStatus.denied:
        _message('Camera access denied. You can choose an existing photo.');
        return false;
      case PermissionStatus.restricted:
      case PermissionStatus.limited:
      case PermissionStatus.provisional:
        _message('Camera access is restricted on this device.');
        return false;
    }
  }

  Future<void> _pick(ImageSource source) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      if (source == ImageSource.camera && !await _cameraAllowed()) return;
      if (!mounted) return;
      final file = await _picker.pickImage(
        source: source,
        maxWidth: 960,
        maxHeight: 960,
        imageQuality: 80,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      await _store.save(bytes);
      if (mounted) _image = bytes;
    } on Exception {
      _message('Could not open or save the photo.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final image = _image;
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (image == null)
            const Icon(Icons.add_a_photo_outlined, size: 74)
          else
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.memory(image, height: 280, fit: BoxFit.contain),
            ),
          const SizedBox(height: 20),
          if (_busy) const LinearProgressIndicator(),
          if (!kIsWeb)
            FilledButton.icon(
              onPressed: _busy ? null : () => _pick(ImageSource.camera),
              icon: const Icon(Icons.camera_alt_outlined),
              label: const Text('Take photo'),
            ),
          OutlinedButton(
            onPressed: _busy ? null : () => _pick(ImageSource.gallery),
            child: const Text('Choose photo'),
          ),
        ],
      ),
    );
  }
}
