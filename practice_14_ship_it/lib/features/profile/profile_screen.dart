import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _picker = ImagePicker();
  String? _path;
  bool _busy = true;

  @override
  void initState() {
    super.initState();
    unawaited(_restore());
  }

  void _message(String text) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
    }
  }

  Future<void> _restore() async {
    try {
      final prefs = context.read<SharedPreferencesAsync>();
      final path = await prefs.getString('avatarPath');
      if (path != null && await File(path).exists() && mounted) {
        setState(() => _path = path);
      }
      if (Platform.isAndroid) {
        final lost = await _picker.retrieveLostData();
        final files = lost.files;
        if (files != null && files.isNotEmpty) await _save(files.first, prefs);
      }
    } catch (_) {
      _message('Could not restore the photo.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _save(XFile photo, SharedPreferencesAsync prefs) async {
    final directory = await getApplicationDocumentsDirectory();
    final target = File('${directory.path}/avatar.jpg');
    await File(photo.path).copy(target.path);
    await prefs.setString('avatarPath', target.path);
    await FileImage(target).evict();
    if (mounted) setState(() => _path = target.path);
  }

  Future<void> _pick(ImageSource source) async {
    if (_busy) return;
    final prefs = context.read<SharedPreferencesAsync>();
    setState(() => _busy = true);
    try {
      if (source == ImageSource.camera) {
        final status = await Permission.camera.request();
        if (!mounted) return;
        switch (status) {
          case PermissionStatus.granted:
            break;
          case PermissionStatus.permanentlyDenied:
            await showDialog<void>(
              context: context,
              builder: (dialogContext) => AlertDialog(
                title: const Text('Camera permission blocked'),
                content: const Text(
                  'Allow camera access in app settings to take a profile photo.',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(dialogContext),
                    child: const Text('Cancel'),
                  ),
                  TextButton(
                    onPressed: () async {
                      Navigator.pop(dialogContext);
                      if (!await openAppSettings()) {
                        _message('Could not open app settings.');
                      }
                    },
                    child: const Text('Open settings'),
                  ),
                ],
              ),
            );
            return;
          case PermissionStatus.denied:
            _message(
              'Camera access was denied. You can still choose from Gallery.',
            );
            return;
          case PermissionStatus.restricted:
          case PermissionStatus.limited:
          case PermissionStatus.provisional:
            _message('Camera access is restricted on this device.');
            return;
        }
      }
      final photo = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        imageQuality: 85,
      );
      if (!mounted || photo == null) return;
      await _save(photo, prefs);
    } catch (_) {
      _message('Could not open or save the photo. Please try again.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final path = _path;
    return Scaffold(
      appBar: AppBar(title: const Text('My profile')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Center(
            child: CircleAvatar(
              radius: 64,
              backgroundImage: path == null ? null : FileImage(File(path)),
              child: path == null
                  ? const Text('AS', style: TextStyle(fontSize: 32))
                  : null,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Sagynayev Alimzhan',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 22),
          ),
          const Text('Thursday 16:00–17:00', textAlign: TextAlign.center),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _busy ? null : () => _pick(ImageSource.gallery),
            icon: const Icon(Icons.photo_library),
            label: const Text('Gallery'),
          ),
          OutlinedButton.icon(
            onPressed: _busy ? null : () => _pick(ImageSource.camera),
            icon: const Icon(Icons.camera_alt),
            label: const Text('Camera'),
          ),
          if (_busy) const Center(child: CircularProgressIndicator()),
        ],
      ),
    );
  }
}
