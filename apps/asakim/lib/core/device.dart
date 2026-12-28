import 'dart:convert';

import 'package:asakim_data/asakim_data.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

/// What the phone does for the app. Tests replace it.
class Device {
  const Device();

  /// A small picture, ready to be kept in the ledger, or null.
  Future<String?> picture({required bool camera}) async {
    final f = await ImagePicker().pickImage(
      source: camera ? ImageSource.camera : ImageSource.gallery,
      maxWidth: 1000,
      maxHeight: 1000,
      imageQuality: 55,
    );
    if (f == null) return null;
    final bytes = await f.readAsBytes();
    // Beyond this, a picture would slow the ledger down.
    return bytes.length > 600000 ? null : base64Encode(bytes);
  }

  Future<bool> open(String url) => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);

  /// Opens WhatsApp with the message ready. The person sends it, or not.
  Future<bool> whatsApp(String phone, String message) =>
      open('https://wa.me/${phone.replaceAll(RegExp(r'\D'), '')}?text=${Uri.encodeComponent(message)}');

  Future<void> shareFile(String name, String text, String mime) async {
    await SharePlus.instance.share(
      ShareParams(files: [XFile.fromData(utf8.encode(text), mimeType: mime, name: name)], fileNameOverrides: [name]),
    );
  }

  Future<void> shareText(String text) async => SharePlus.instance.share(ShareParams(text: text));
}

class PhoneSafe implements TokenSafe {
  const PhoneSafe();

  static const _s = FlutterSecureStorage();

  @override
  Future<String?> read() async {
    try {
      return await _s.read(key: 'token');
    } on Object {
      // A safe that cannot be opened any more means signing in again, not a blocked app.
      return null;
    }
  }

  @override
  Future<void> write(String? token) => token == null ? _s.delete(key: 'token') : _s.write(key: 'token', value: token);
}
