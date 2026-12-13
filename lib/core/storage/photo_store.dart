import 'dart:convert';
import 'dart:typed_data';

import 'text_store.dart';

class PhotoStore {
  const PhotoStore(this.key);
  final String key;

  TextStore get _file => TextStore('photo_${Uri.encodeComponent(key)}');
  Future<Uint8List?> read() async {
    final saved = await _file.read();
    return saved == null ? null : base64Decode(saved);
  }

  Future<void> save(Uint8List bytes) => _file.write(base64Encode(bytes));
}
