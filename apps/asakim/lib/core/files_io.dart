import 'dart:io';
import 'dart:typed_data';

Future<Uint8List> readFile(String path) => File(path).readAsBytes();
String tempFolder() => Directory.systemTemp.path;
